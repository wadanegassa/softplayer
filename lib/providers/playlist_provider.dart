import 'dart:io';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import '../models/media_model.dart';
import '../services/storage_service.dart';

enum SortMode { dateAdded, alphabetical, recent, size, duration }

/// Resolve when a file was added/downloaded. Prefer existing value, then
/// MediaStore / photo create time, then filesystem mtime, then now.
int _resolveDateAddedMs({
  required Map<String, dynamic>? existing,
  required String path,
  int? hintMs,
}) {
  final existingMs = existing?['dateAdded'];
  if (existingMs is int && existingMs > 0) return existingMs;

  if (hintMs != null && hintMs > 0) {
    // MediaStore often uses seconds; normalize to ms.
    return hintMs < 100000000000 ? hintMs * 1000 : hintMs;
  }

  try {
    if (path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return file.lastModifiedSync().millisecondsSinceEpoch;
      }
    }
  } catch (_) {}

  return DateTime.now().millisecondsSinceEpoch;
}

// Background processor for audio media - Returns Maps for safe Isolate transfer
List<Map<String, dynamic>> _processAudioBatch(Map<String, dynamic> args) {
  final List<dynamic> rawSongs = args['songs'];
  final Map<String, Map<String, dynamic>> existingData = args['existingData'];
  final String audioThumbsPath = args['audioThumbsPath'];
  
  return rawSongs.map((songMap) {
    final String id = songMap['_id'].toString(); // on_audio_query uses _id in getMap
    final String path = songMap['_data'] ?? '';
    final existing = existingData[id];
    
    String folderName = 'Unknown';
    try {
      final lastSeparator = path.lastIndexOf('/');
      if (lastSeparator != -1) {
        final secondLastSeparator = path.lastIndexOf('/', lastSeparator - 1);
        if (secondLastSeparator != -1) {
          folderName = path.substring(secondLastSeparator + 1, lastSeparator);
        } else {
          folderName = path.substring(0, lastSeparator).split('/').last;
        }
      }
    } catch (_) {}

    final rawDate = songMap['date_added'] ??
        songMap['_date_added'] ??
        songMap['DATE_ADDED'] ??
        songMap['date_modified'] ??
        songMap['_date_modified'];
    final hint = rawDate is int
        ? rawDate
        : (rawDate != null ? int.tryParse('$rawDate') : null);

    return {
      'id': id,
      'title': songMap['title'] ?? 'Unknown',
      'artist': songMap['artist'] == '<unknown>' ? 'Unknown Artist' : (songMap['artist'] ?? 'Unknown Artist'),
      'album': songMap['album'] == '<unknown>' ? 'Unknown Album' : (songMap['album'] ?? 'Unknown Album'),
      'path': path,
      'artPath': existing?['artPath'] ?? '$audioThumbsPath/$id.jpg',
      'durationMs': songMap['duration'] ?? 0,
      'isVideo': false,
      'isFavorite': existing?['isFavorite'] ?? false,
      'playCount': existing?['playCount'] ?? 0,
      'lastPlayed': existing?['lastPlayed'] != null
          ? DateTime.parse(existing!['lastPlayed']).millisecondsSinceEpoch
          : null,
      'folder': folderName,
      'size': songMap['_size'] ?? songMap['size'] ?? 0,
      'dateAdded': _resolveDateAddedMs(
        existing: existing,
        path: path,
        hintMs: hint,
      ),
    };
  }).toList();
}

List<Map<String, dynamic>> _processVideoBatch(Map<String, dynamic> args) {
  final List<dynamic> rawVideos = args['videos'];
  final Map<String, Map<String, dynamic>> existingData = args['existingData'];
  final String videoThumbsPath = args['videoThumbsPath'];

  return rawVideos.map((videoMap) {
    final String id = videoMap['id'];
    final String path = videoMap['path'];
    final existing = existingData[id];
    
    final thumbFile = File('$videoThumbsPath/$id.jpg');
    String? artPath = existing?['artPath'];
    if (artPath == null && thumbFile.existsSync()) {
      artPath = thumbFile.path;
    }

    final hint = videoMap['dateAddedMs'] is int
        ? videoMap['dateAddedMs'] as int
        : null;

    return {
      'id': id,
      'title': videoMap['title'] ?? 'Unknown Video',
      'artist': 'Local Video',
      'album': 'Videos',
      'path': path,
      'artPath': artPath,
      'durationMs': videoMap['durationMs'] ?? 0,
      'isVideo': true,
      'isFavorite': existing?['isFavorite'] ?? false,
      'playCount': existing?['playCount'] ?? 0,
      'lastPlayed': existing?['lastPlayed'] != null
          ? (existing!['lastPlayed'] is int
              ? existing['lastPlayed']
              : DateTime.parse(existing['lastPlayed']).millisecondsSinceEpoch)
          : null,
      'folder': videoMap['folder'] ?? 'Unknown',
      'size': videoMap['size'] ?? 0,
      'dateAdded': _resolveDateAddedMs(
        existing: existing,
        path: path,
        hintMs: hint,
      ),
    };
  }).toList();
}

// Top-level function for background file crawling
List<Map<String, String>> _findMediaFiles(Map<String, dynamic> args) {
  final List<String> dirPaths = args['dirPaths'];
  final Set<String> audioExtensions = args['audioExtensions'];
  final Set<String> videoExtensions = args['videoExtensions'];
  
  final List<Map<String, String>> results = [];
  
  for (final path in dirPaths) {
    final dir = Directory(path);
    if (!dir.existsSync()) continue;
    
    try {
      final entities = dir.listSync(recursive: true, followLinks: false);
      for (final entity in entities) {
        if (entity is File) {
          final filePath = entity.path;
          final ext = filePath.split('.').last.toLowerCase();
          
          if (audioExtensions.contains(ext) || videoExtensions.contains(ext)) {
            String modifiedMs = '0';
            try {
              modifiedMs =
                  entity.lastModifiedSync().millisecondsSinceEpoch.toString();
            } catch (_) {}
            results.add({
              'path': filePath,
              'ext': ext,
              'name': filePath.split('/').last,
              'folder': entity.parent.path.split('/').last,
              'size': entity.lengthSync().toString(),
              'modifiedMs': modifiedMs,
            });
          }
        }
      }
    } catch (_) {}
  }
  return results;
}

class PlaylistProvider with ChangeNotifier {
  final StorageService storageService;
  final OnAudioQuery _audioQuery = OnAudioQuery();

  List<MediaModel> _allMedia = [];
  List<MediaModel> _audioMedia = [];
  List<MediaModel> _videoMedia = [];
  List<MediaModel> _favorites = [];
  List<MediaModel> _audioFavorites = [];
  List<MediaModel> _videoFavorites = [];

  Map<String, List<String>> _playlists = {};
  Map<String, bool> _playlistsMetadata = {};
  Map<String, List<String>> _audioPlaylists = {};
  Map<String, List<String>> _videoPlaylists = {};
  Map<String, List<MediaModel>> _audioFolders = {};
  Map<String, List<MediaModel>> _videoFolders = {};
  List<String> _audioFolderNames = [];
  List<String> _videoFolderNames = [];
  Map<String, List<MediaModel>> _audioAlbums = {};
  List<String> _audioAlbumNames = [];
  Map<String, List<MediaModel>> _audioArtists = {};
  List<String> _audioArtistNames = [];
  bool _isScanning = false;

  static const _audioExtensions = {
    'mp3', 'wav', 'flac', 'aac', 'opus', 'ogg', 'm4a', 'wma', 'aiff', 'amr'
  };
  static const _videoExtensions = {
    '3g2', '3gp', '3gpp', 'amv', 'asf', 'avi', 'avchd', 'bik', 'divx', 'dpg',
    'dv', 'dvr-ms', 'f4v', 'flv', 'gxf', 'h261', 'h263', 'h264', 'h265', 'hevc',
    'ifo', 'ivf', 'k3g', 'm1v', 'm2p', 'm2t', 'm2ts', 'm2v', 'm4v', 'mk3d',
    'mks', 'mkv', 'mov', 'mp2v', 'mp4', 'mp4v', 'mpe', 'mpeg', 'mpg', 'mpl',
    'mpls', 'mpv', 'msdvr', 'mts', 'mtv', 'mxf', 'nsv', 'nut', 'nuv', 'ogm',
    'ogv', 'ogx', 'qt', 'rm', 'rmvb', 'roq', 'skm', 'ssif', 'svi', 'swf',
    'tod', 'tp', 'tpr', 'trp', 'ts', 'vcd', 'vivo', 'vob', 'vp6', 'vp7',
    'vp8', 'vp9', 'webm', 'wmv', 'wtv', 'xvid', 'y4m', 'yuv'
  };

  List<MediaModel> get allMedia => _allMedia;
  List<MediaModel> get recentMedia => storageService.getRecentMedia();
  List<MediaModel> get audioMedia => _audioMedia;
  List<MediaModel> get videoMedia => _videoMedia;

  List<MediaModel> get favorites => _favorites;
  List<MediaModel> get audioFavorites => _audioFavorites;
  List<MediaModel> get videoFavorites => _videoFavorites;

  Map<String, List<String>> get playlists => _playlists;

  // Getters for playlists filtered by content type
  Map<String, List<String>> get audioPlaylists => _audioPlaylists;
  Map<String, List<String>> get videoPlaylists => _videoPlaylists;

  // Getters for folders filtered by content type
  Map<String, List<MediaModel>> get audioFolders => _audioFolders;
  Map<String, List<MediaModel>> get videoFolders => _videoFolders;
  List<String> get audioFolderNames => _audioFolderNames;
  List<String> get videoFolderNames => _videoFolderNames;
  Map<String, List<MediaModel>> get audioAlbums => _audioAlbums;
  List<String> get audioAlbumNames => _audioAlbumNames;
  Map<String, List<MediaModel>> get audioArtists => _audioArtists;
  List<String> get audioArtistNames => _audioArtistNames;

  bool get isScanning => _isScanning;
  SortMode _sortMode = SortMode.dateAdded;

  SortMode get sortMode => _sortMode;
  set sortMode(SortMode mode) {
    if (_sortMode == mode) return;
    _sortMode = mode;
    storageService.setSortMode(mode.name);
    _updateFilteredLists();
  }

  PlaylistProvider({required this.storageService}) {
    final saved = storageService.getSortMode();
    if (saved != null) {
      _sortMode = SortMode.values.firstWhere(
        (m) => m.name == saved,
        orElse: () => SortMode.dateAdded,
      );
    }
    _loadFromStorage();
  }

  Future<void> _updateFilteredLists() async {
    // Perform filtering and grouping on the main thread.
    // O(N) filtering of ~2000-5000 items is negligible (< 10ms).
    
    // Create a copy to sort
    List<MediaModel> sortedMedia = List.from(_allMedia);
    
    if (_sortMode == SortMode.dateAdded) {
      // Newest downloads / newly indexed files first.
      sortedMedia.sort((a, b) {
        final aDate = a.dateAdded;
        final bDate = b.dateAdded;
        if (aDate == null && bDate == null) {
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        }
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        final cmp = bDate.compareTo(aDate);
        if (cmp != 0) return cmp;
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });
    } else if (_sortMode == SortMode.alphabetical) {
      sortedMedia.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    } else if (_sortMode == SortMode.recent) {
      // Sort by lastPlayed if available, otherwise stay as is (already reversed sometimes)
      sortedMedia.sort((a, b) {
        if (a.lastPlayed == null && b.lastPlayed == null) return 0;
        if (a.lastPlayed == null) return 1;
        if (b.lastPlayed == null) return -1;
        return b.lastPlayed!.compareTo(a.lastPlayed!);
      });
    } else if (_sortMode == SortMode.size) {
      sortedMedia.sort((a, b) => b.size.compareTo(a.size));
    } else if (_sortMode == SortMode.duration) {
      sortedMedia.sort((a, b) => b.durationMs.compareTo(a.durationMs));
    }

    _audioMedia = List.unmodifiable(sortedMedia.where((m) => !m.isVideo));
    _videoMedia = List.unmodifiable(sortedMedia.where((m) => m.isVideo));
    _favorites = List.unmodifiable(sortedMedia.where((m) => m.isFavorite));
    _audioFavorites = List.unmodifiable(_audioMedia.where((m) => m.isFavorite));
    _videoFavorites = List.unmodifiable(_videoMedia.where((m) => m.isFavorite));

    final Map<String, List<MediaModel>> audioFoldersMap = {};
    final List<String> audioOrder = [];
    for (var media in _audioMedia) {
      final folder = media.folder ?? 'Unknown';
      if (!audioFoldersMap.containsKey(folder)) {
        audioOrder.add(folder);
      }
      audioFoldersMap.putIfAbsent(folder, () => []).add(media);
    }
    _audioFolders = audioFoldersMap;
    _audioFolderNames = audioOrder;

    final Map<String, List<MediaModel>> videoFoldersMap = {};
    final List<String> videoOrder = [];
    for (var media in _videoMedia) {
      final folder = media.folder ?? 'Unknown';
      if (!videoFoldersMap.containsKey(folder)) {
        videoOrder.add(folder);
      }
      videoFoldersMap.putIfAbsent(folder, () => []).add(media);
    }
    _videoFolders = videoFoldersMap;
    _videoFolderNames = videoOrder;

    final Map<String, List<MediaModel>> albumsMap = {};
    final List<String> albumOrder = [];
    for (var media in _audioMedia) {
      final album = media.album;
      if (!albumsMap.containsKey(album)) {
        albumOrder.add(album);
      }
      albumsMap.putIfAbsent(album, () => []).add(media);
    }
    _audioAlbums = albumsMap;
    _audioAlbumNames = albumOrder;

    final Map<String, List<MediaModel>> artistsMap = {};
    final List<String> artistOrder = [];
    for (var media in _audioMedia) {
      final artist = media.artist;
      if (!artistsMap.containsKey(artist)) {
        artistOrder.add(artist);
      }
      artistsMap.putIfAbsent(artist, () => []).add(media);
    }
    _audioArtists = artistsMap;
    _audioArtistNames = artistOrder;

    _updateFilteredPlaylists();
    notifyListeners();
  }

  void _updateFilteredPlaylists() {
    final Map<String, List<String>> audioResults = {};
    final Map<String, List<String>> videoResults = {};

    _playlists.forEach((name, ids) {
      final isAudio = _playlistsMetadata[name] ?? true;
      if (isAudio) {
        audioResults[name] = ids;
      } else {
        videoResults[name] = ids;
      }
    });

    _audioPlaylists = audioResults;
    _videoPlaylists = videoResults;
  }



  Future<void> _loadFromStorage() async {
    _allMedia = storageService.getAllMedia();

    _playlists = storageService.getAllPlaylists();
    _playlistsMetadata = storageService.getAllPlaylistsMetadata();
    
    // Validate that files still exist on disk immediately after loading
    await _validateMediaExistence();
    await _backfillDateAdded();
    
    await _updateFilteredLists();
  }

  /// Fill missing dateAdded from filesystem mtime so "Last Added" works
  /// for libraries scanned before this field existed.
  Future<void> _backfillDateAdded() async {
    var changed = false;
    for (var i = 0; i < _allMedia.length; i++) {
      final media = _allMedia[i];
      if (media.dateAdded != null) continue;
      DateTime? added;
      try {
        final file = File(media.path);
        if (await file.exists()) {
          added = await file.lastModified();
        }
      } catch (_) {}
      added ??= DateTime.fromMillisecondsSinceEpoch(0);
      _allMedia[i] = media.copyWith(dateAdded: added);
      changed = true;
    }
    if (changed) {
      await storageService.saveAllMedia(_allMedia);
    }
  }

  /// Removes media items from library and playlists if their files no longer exist on disk.
  Future<void> _validateMediaExistence() async {
    if (_allMedia.isEmpty) return;

    List<MediaModel> existingMedia = [];
    List<String> removedIds = [];

    // Check existence of each file
    for (final media in _allMedia) {
      if (await File(media.path).exists()) {
        existingMedia.add(media);
      } else {
        removedIds.add(media.id);
        debugPrint('Ghost file detected and filtered: ${media.path}');
      }
    }

    if (removedIds.isNotEmpty) {
      _allMedia = existingMedia;
      
      // Update persistent storage
      await storageService.saveAllMedia(_allMedia);
      
      // Clean up playlists: remove dead IDs from all playlists
      final allPlaylists = storageService.getAllPlaylists();
      bool playlistsChanged = false;

      for (final entry in allPlaylists.entries) {
        final playlistName = entry.key;
        final ids = entry.value;
        
        final filteredIds = ids.where((id) => !removedIds.contains(id)).toList();
        if (filteredIds.length != ids.length) {
          await storageService.setPlaylist(playlistName, filteredIds);
          playlistsChanged = true;
        }
      }

      if (playlistsChanged) {
        _playlists = storageService.getAllPlaylists();
      }
      
      notifyListeners();
    }
  }

  /// Returns true if media access is available. Prompts only when still denied.
  Future<bool> _ensureMediaPermissions() async {
    if (Platform.isAndroid) {
      final sdkInt = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
      if (sdkInt >= 33) {
        final audio = await Permission.audio.status;
        final videos = await Permission.videos.status;
        final photos = await Permission.photos.status;
        if (audio.isGranted || videos.isGranted || photos.isGranted) {
          return true;
        }
        if (audio.isPermanentlyDenied &&
            videos.isPermanentlyDenied &&
            photos.isPermanentlyDenied) {
          return false;
        }
        final statuses = await [
          Permission.audio,
          Permission.videos,
          Permission.photos,
        ].request();
        return statuses[Permission.audio]?.isGranted == true ||
            statuses[Permission.videos]?.isGranted == true ||
            statuses[Permission.photos]?.isGranted == true;
      }

      final storage = await Permission.storage.status;
      if (storage.isGranted) return true;
      if (storage.isPermanentlyDenied) return false;
      return (await Permission.storage.request()).isGranted;
    }

    final photos = await Permission.photos.status;
    if (photos.isGranted || photos.isLimited) return true;
    if (photos.isPermanentlyDenied) return false;
    final result = await Permission.photos.request();
    return result.isGranted || result.isLimited;
  }

  Future<void> scanMedia() async {
    if (_isScanning) return;
    _isScanning = true;
    notifyListeners();
    debugPrint("Starting media scan...");

    try {
      // 1. Permissions — only prompt if not already granted (never nag every scan).
      debugPrint("Checking media permissions...");
      final permissionsGranted = await _ensureMediaPermissions();
      debugPrint("Permissions check complete. Granted: $permissionsGranted");

      // 2. Audio Query (on_audio_query)
      try {
        debugPrint("Querying songs...");
        final songs = await _audioQuery.querySongs(
          sortType: SongSortType.DATE_ADDED,
          orderType: OrderType.DESC_OR_GREATER,
          uriType: UriType.EXTERNAL,
        );
        debugPrint("Found ${songs.length} songs.");

        final Directory appDocDir = await getApplicationDocumentsDirectory();
        final String audioThumbsPath = '${appDocDir.path}/audio_thumbs';
        final Directory audioThumbsDir = Directory(audioThumbsPath);
        if (!await audioThumbsDir.exists()) {
          await audioThumbsDir.create(recursive: true);
        }

        final List<Map<String, dynamic>> rawSongs = songs.map((s) => Map<String, dynamic>.from(s.getMap)).toList();
        final Map<String, Map<String, dynamic>> existingAudioData = {
          for (var m in _allMedia.where((m) => !m.isVideo))
            m.id: {
              'artPath': m.artPath,
              'isFavorite': m.isFavorite,
              'playCount': m.playCount,
              'lastPlayed': m.lastPlayed?.toIso8601String(),
              'dateAdded': m.dateAdded?.millisecondsSinceEpoch,
            }
        };

        final List<Map<String, dynamic>> processedAudioData = await compute(_processAudioBatch, {
          'songs': rawSongs,
          'existingData': existingAudioData,
          'audioThumbsPath': audioThumbsPath,
        });

        // Retain existing videos while updating audio
        final List<MediaModel> existingVideosForAudioScan = _allMedia.where((m) => m.isVideo).toList();
        _allMedia = processedAudioData.map((data) => MediaModel.fromMap(data)).toList();
        _allMedia.addAll(existingVideosForAudioScan);

        debugPrint("Audio artwork extraction skipped (deferred to lazy loading).");
      } catch (e) {
        debugPrint("Audio query failed: $e");
      }


      // 3. Video Query (photo_manager)
      try {
        debugPrint("Checking photo_manager permissions...");
        var ps = await PhotoManager.getPermissionState(
          requestOption: const PermissionRequestOption(),
        );
        if (!ps.hasAccess) {
          ps = await PhotoManager.requestPermissionExtend();
        }

        if (ps.isAuth || ps == PermissionState.limited) {
          final filterOption = FilterOptionGroup(
            orders: [
              const OrderOption(
                type: OrderOptionType.createDate,
                asc: false,
              ),
            ],
          );
          final List<AssetPathEntity> videoPaths = await PhotoManager.getAssetPathList(
            type: RequestType.video,
            filterOption: filterOption,
          );

          final Directory appDocDir = await getApplicationDocumentsDirectory();
          final String videoThumbsPath = '${appDocDir.path}/video_thumbs';
          final Directory videoThumbsDir = Directory(videoThumbsPath);
          if (!await videoThumbsDir.exists()) await videoThumbsDir.create(recursive: true);

          final Map<String, Map<String, dynamic>> existingVideoData = {
            for (var m in _allMedia.where((m) => m.isVideo))
              m.id: m.toMap()
          };

          final List<Map<String, dynamic>> rawVideos = [];
          final Set<String> seenIds = {};
          
          for (final path in videoPaths) {
            try {
              final int assetCount = await path.assetCountAsync;
              if (assetCount == 0) continue;

              final List<AssetEntity> videoAssets = await path.getAssetListPaged(page: 0, size: assetCount.clamp(1, 10000));
              for (final video in videoAssets) {
                if (seenIds.contains(video.id)) continue;
                
                final file = await video.file;
                if (file != null) {
                  String folderName = 'Videos';
                  try {
                    folderName = file.parent.path.split('/').last;
                  } catch (_) {}
                  
                  seenIds.add(video.id);
                  rawVideos.add({
                    'id': video.id,
                    'title': video.title ?? 'Video ${video.id}',
                    'path': file.path,
                    'durationMs': video.duration * 1000,
                    'folder': folderName,
                    'size': await file.length(),
                    'dateAddedMs': video.createDateTime.millisecondsSinceEpoch,
                  });
                }
              }
            } catch (innerE) {
              debugPrint("Failed to load path ${path.name}: $innerE");
            }
          }
          debugPrint("Found ${rawVideos.length} unique videos.");

          final List<Map<String, dynamic>> processedVideoData = await compute(_processVideoBatch, {
            'videos': rawVideos,
            'existingData': existingVideoData,
            'videoThumbsPath': videoThumbsPath,
          });

          final List<MediaModel> processedVideo = processedVideoData.map((data) => MediaModel.fromMap(data)).toList();

          // Video thumbnail generation is deferred to lazy loading in the UI.
          // We assign the destination artPath here so the UI knows where to save/cache it.
          for (int i = 0; i < processedVideo.length; i++) {
            final video = processedVideo[i];
            final String safeId = video.id.replaceAll('/', '_');
            final thumbPath = '$videoThumbsPath/$safeId.jpg';
            processedVideo[i] = video.copyWith(artPath: thumbPath);
          }

          // Retain existing audios while updating videos
          final List<MediaModel> existingAudiosForVideoScan = _allMedia.where((m) => !m.isVideo).toList();
          _allMedia = existingAudiosForVideoScan;
          _allMedia.addAll(processedVideo);
          
        } else {
          debugPrint("PhotoManager permission NOT authorized.");
        }
      } catch (e) {
        debugPrint("Video query failed: $e");
      }
      debugPrint("Saving ${_allMedia.length} total media items to storage.");
      await storageService.saveAllMedia(_allMedia);

      // 4. Deep Scan Fallback for missing file types
      debugPrint("Starting Deep Scan Fallback...");
      await _performDeepScan();
      
      await storageService.saveAllMedia(_allMedia);

      // Final validation to ensure any files deleted during scan or "ghosts" are removed
      await _validateMediaExistence();
      
      await _updateFilteredLists();
      debugPrint("Saving ${_allMedia.length} total media items to storage after deep scan.");
      await storageService.saveAllMedia(_allMedia);
    } catch (e, stack) {
      debugPrint("CRITICAL Error scanning media: $e");
      debugPrint(stack.toString());
    }

    _isScanning = false;
    await _loadFromStorage();
    debugPrint("Media scan complete.");
  }

  Future<void> toggleFavorite(MediaModel media) async {
    await storageService.toggleFavorite(media.id);
    await _loadFromStorage();
  }

  Future<void> toggleFavoritesBatch(List<String> ids) async {
    for (final id in ids) {
      await storageService.toggleFavorite(id);
    }
    await _loadFromStorage();
  }

  Future<void> createPlaylist(String name, bool isAudio) async {
    await storageService.createPlaylist(name, isAudio);
    await _loadFromStorage();
  }

  Future<void> deletePlaylist(String name) async {
    await storageService.deletePlaylist(name);
    await _loadFromStorage();
  }

  Future<void> addToPlaylist(String playlistName, MediaModel media) async {
    final isAudioPlaylist = _playlistsMetadata[playlistName] ?? true;
    if (isAudioPlaylist == media.isVideo) {
      // Type mismatch: User tried to add video to audio playlist or vice-versa
      return;
    }
    await storageService.addToPlaylist(playlistName, media.id);
    await _loadFromStorage();
  }

  Future<void> addToPlaylistBatch(String playlistName, List<String> ids) async {
    final isAudioPlaylist = _playlistsMetadata[playlistName] ?? true;
    for (final id in ids) {
      final media = storageService.getMedia(id);
      if (media != null && isAudioPlaylist != media.isVideo) {
        await storageService.addToPlaylist(playlistName, id);
      }
    }
    await _loadFromStorage();
  }

  Future<void> removeFromPlaylist(String playlistName, MediaModel media) async {
    await storageService.removeFromPlaylist(playlistName, media.id);
    await _loadFromStorage();
  }

  List<MediaModel> getPlaylistMedia(String name, {bool audio = true}) {
    return storageService.getPlaylistMedia(name);
  }

  Duration getTotalDuration(String playlistName) {
    final media = getPlaylistMedia(playlistName);
    int totalMs = 0;
    for (var m in media) {
      totalMs += m.durationMs;
    }
    return Duration(milliseconds: totalMs);
  }

  Duration getTotalFavoritesDuration(bool isAudio) {
    final favorites = isAudio ? audioFavorites : videoFavorites;
    int totalMs = 0;
    for (var m in favorites) {
      totalMs += m.durationMs;
    }
    return Duration(milliseconds: totalMs);
  }

  void filterMedia(String query) {
    if (query.isEmpty) {
      _loadFromStorage();
    } else {
      _allMedia = storageService
          .getAllMedia()
          .where(
            (m) =>
                m.title.toLowerCase().contains(query.toLowerCase()) ||
                m.artist.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
      _updateFilteredLists(); // Re-apply sorting and update other lists after filtering
    }
  }

  Future<void> deleteMediaBatch(List<String> ids) async {
    for (final id in ids) {
      final media = storageService.getMedia(id);
      if (media == null) continue;
      
      try {
        final file = File(media.path);
        if (await file.exists()) {
          await file.delete();
        }
        await storageService.deleteMedia(id);
      } catch (e) {
        debugPrint('Error deleting file $id: $e');
      }
    }
    _loadFromStorage();
  }

  Future<void> _performDeepScan() async {
    final List<String> searchPaths = [
      '/storage/emulated/0/Download',
      '/storage/emulated/0/Music',
      '/storage/emulated/0/Movies',
      '/storage/emulated/0/DCIM',
      '/storage/emulated/0/Pictures',
      '/storage/emulated/0/WhatsApp/Media/WhatsApp Video',
      '/storage/emulated/0/WhatsApp/Media/WhatsApp Audio',
      '/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Video',
      '/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Audio',
    ];

    final results = await compute(_findMediaFiles, {
      'dirPaths': searchPaths,
      'audioExtensions': _audioExtensions,
      'videoExtensions': _videoExtensions,
    });

    if (results.isEmpty) return;

    final Directory appDocDir = await getApplicationDocumentsDirectory();
    final String thumbsPath = '${appDocDir.path}/manual_thumbs';
    final Directory thumbsDir = Directory(thumbsPath);
    if (!await thumbsDir.exists()) {
      await thumbsDir.create(recursive: true);
    }

    for (final fileInfo in results) {
      final path = fileInfo['path']!;
      final ext = fileInfo['ext']!;
      final isVideo = _videoExtensions.contains(ext);

      // Deduplicate by path
      if (_allMedia.any((m) => m.path == path)) continue;

      final id = 'manual_${path.hashCode}';
      final existing = storageService.getMedia(id);
      String? artPath = existing?.artPath;

      if (isVideo && artPath == null) {
        final thumbFile = File('$thumbsPath/$id.jpg');
        if (await thumbFile.exists()) {
          artPath = thumbFile.path;
        } else {
          final thumbData = await VideoThumbnail.thumbnailData(
            video: path,
            imageFormat: ImageFormat.JPEG,
            maxHeight: 300,
            quality: 75,
          );
          await thumbFile.writeAsBytes(thumbData);
          artPath = thumbFile.path;
        }
      }

      final modifiedMs = int.tryParse(fileInfo['modifiedMs'] ?? '0') ?? 0;
      _allMedia.add(MediaModel(
        id: id,
        title: fileInfo['name']!,
        artist: isVideo ? 'Local Video' : 'Unknown Artist',
        album: isVideo ? 'Videos' : 'Unknown Album',
        path: path,
        artPath: artPath,
        durationMs: 0,
        isVideo: isVideo,
        isFavorite: existing?.isFavorite ?? false,
        playCount: existing?.playCount ?? 0,
        lastPlayed: existing?.lastPlayed,
        folder: fileInfo['folder'],
        size: int.tryParse(fileInfo['size'] ?? '0') ?? 0,
        dateAdded: existing?.dateAdded ??
            (modifiedMs > 0
                ? DateTime.fromMillisecondsSinceEpoch(modifiedMs)
                : DateTime.now()),
      ));
    }
  }

  // Removed _crawlDirectory as it's replaced by compute(_findMediaFiles)
}
