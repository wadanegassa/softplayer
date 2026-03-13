import 'dart:io';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import '../models/media_model.dart';
import '../services/storage_service.dart';

// Top-level function for Isolate offloading
Future<String?> _generateVideoThumbnail(Map<String, dynamic> args) async {
  final String videoPath = args['videoPath'];
  final String thumbPath = args['thumbPath'];
  
  try {
    final thumbData = await VideoThumbnail.thumbnailData(
      video: videoPath,
      imageFormat: ImageFormat.JPEG,
      maxHeight: 400,
      quality: 75,
    );

    final thumbFile = File(thumbPath);
    await thumbFile.writeAsBytes(thumbData);
    return thumbPath;
  } catch (e) {
    debugPrint('VideoThumbnail fallback error in Isolate: $e');
  }
  return null;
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
      'lastPlayed': existing?['lastPlayed'] != null ? DateTime.parse(existing!['lastPlayed']).millisecondsSinceEpoch : null,
      'folder': folderName,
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
      'lastPlayed': existing?['lastPlayed'],
      'folder': videoMap['folder'] ?? 'Unknown',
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
            results.add({
              'path': filePath,
              'ext': ext,
              'name': filePath.split('/').last,
              'folder': entity.parent.path.split('/').last,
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
  Map<String, List<String>> _audioPlaylists = {};
  Map<String, List<String>> _videoPlaylists = {};
  Map<String, List<MediaModel>> _audioFolders = {};
  Map<String, List<MediaModel>> _videoFolders = {};
  List<String> _audioFolderNames = [];
  List<String> _videoFolderNames = [];
  bool _isScanning = false;

  static const _audioExtensions = {
    'mp3', 'wav', 'flac', 'aac', 'opus', 'ogg', 'm4a', 'wma', 'aiff', 'amr'
  };
  static const _videoExtensions = {
    'mp4', 'mkv', 'flv', 'avi', 'mov', 'wmv', 'webm', 'vob', '3gp', 'm4v', 'mpg'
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

  bool get isScanning => _isScanning;

  PlaylistProvider({required this.storageService}) {
    _loadFromStorage();
    scanMedia();
  }

  Future<void> _updateFilteredLists() async {
    // Perform filtering and grouping on the main thread.
    // O(N) filtering of ~2000-5000 items is negligible (< 10ms).
    // Avoiding 'compute' here eliminates complex serialization jitter.
    
    _audioMedia = List.unmodifiable(_allMedia.where((m) => !m.isVideo));
    _videoMedia = List.unmodifiable(_allMedia.where((m) => m.isVideo));
    _favorites = List.unmodifiable(_allMedia.where((m) => m.isFavorite));
    _audioFavorites = List.unmodifiable(_audioMedia.where((m) => m.isFavorite));
    _videoFavorites = List.unmodifiable(_videoMedia.where((m) => m.isFavorite));

    final Map<String, List<MediaModel>> audioFoldersMap = {};
    for (var media in _audioMedia) {
      final folder = media.folder ?? 'Unknown';
      audioFoldersMap.putIfAbsent(folder, () => []).add(media);
    }
    _audioFolders = audioFoldersMap;

    final Map<String, List<MediaModel>> videoFoldersMap = {};
    for (var media in _videoMedia) {
      final folder = media.folder ?? 'Unknown';
      videoFoldersMap.putIfAbsent(folder, () => []).add(media);
    }
    _videoFolders = videoFoldersMap;

    _audioFolderNames = List.unmodifiable(audioFoldersMap.keys.toList()..sort());
    _videoFolderNames = List.unmodifiable(videoFoldersMap.keys.toList()..sort());
    
    _updateFilteredPlaylists();
    notifyListeners();
  }

  void _updateFilteredPlaylists() {
    final Map<String, List<String>> audioResults = {};
    final Map<String, List<String>> videoResults = {};

    _playlists.forEach((name, ids) {
      bool hasAudio = false;
      bool hasVideo = false;

      for (final id in ids) {
        final media = storageService.getMedia(id);
        if (media != null) {
          if (media.isVideo) {
            hasVideo = true;
          } else {
            hasAudio = true;
          }
        }
        if (hasAudio && hasVideo) break;
      }

      if (hasAudio) audioResults[name] = ids;
      if (hasVideo) videoResults[name] = ids;
    });

    _audioPlaylists = audioResults;
    _videoPlaylists = videoResults;
  }

  Future<void> _loadFromStorage() async {
    _allMedia = storageService.getAllMedia();
    _playlists = storageService.getAllPlaylists();
    await _updateFilteredLists();
  }

  Future<void> scanMedia() async {
    if (_isScanning) return;
    _isScanning = true;
    notifyListeners();
    debugPrint("Starting media scan...");

    try {
      // 1. Permission Handling using permission_handler
      debugPrint("Checking and requesting permissions...");

      await [
        Permission.storage,
        Permission.audio,
        Permission.videos,
        Permission.photos,
      ].request();

      // 2. Audio Query (on_audio_query)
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
          }
      };

      final List<Map<String, dynamic>> processedAudioData = await compute(_processAudioBatch, {
        'songs': rawSongs,
        'existingData': existingAudioData,
        'audioThumbsPath': audioThumbsPath,
      });

      _allMedia = processedAudioData.map((data) => MediaModel.fromMap(data)).toList();

      // 3. Video Query (photo_manager)
      debugPrint("Requesting photo_manager permissions...");
      final PermissionState ps = await PhotoManager.requestPermissionExtend();
      
      if (ps.isAuth || ps == PermissionState.limited) {
        final List<AssetPathEntity> videoPaths = await PhotoManager.getAssetPathList(type: RequestType.video);

        final String videoThumbsPath = '${appDocDir.path}/video_thumbs';
        final Directory videoThumbsDir = Directory(videoThumbsPath);
        if (!await videoThumbsDir.exists()) await videoThumbsDir.create(recursive: true);

        final Map<String, Map<String, dynamic>> existingVideoData = {
          for (var m in _allMedia.where((m) => m.isVideo))
            m.id: m.toMap()
        };

        final List<Map<String, dynamic>> rawVideos = [];
        for (final path in videoPaths) {
          final int assetCount = await path.assetCountAsync;
          if (assetCount == 0 || path.isAll) continue;

          final List<AssetEntity> videoAssets = await path.getAssetListRange(start: 0, end: assetCount);
          for (final video in videoAssets) {
            final file = await video.file;
            if (file != null) {
              rawVideos.add({
                'id': video.id,
                'title': video.title ?? 'Video ${video.id}',
                'path': file.path,
                'durationMs': video.duration * 1000,
                'folder': path.name,
              });
            }
          }
        }

        final List<Map<String, dynamic>> processedVideoData = await compute(_processVideoBatch, {
          'videos': rawVideos,
          'existingData': existingVideoData,
          'videoThumbsPath': videoThumbsPath,
        });

        final List<MediaModel> processedVideo = processedVideoData.map((data) => MediaModel.fromMap(data)).toList();

        // Combine and deduplicate
        final Set<String> audioPaths = _allMedia.map((m) => m.path).toSet();
        for (var v in processedVideo) {
          if (!audioPaths.contains(v.path)) {
            _allMedia.add(v);
          }
        }
      } else {
        debugPrint("PhotoManager permission NOT authorized.");
      }

      debugPrint("Saving ${_allMedia.length} total media items to storage.");
      await storageService.saveAllMedia(_allMedia);

      // 4. Deep Scan Fallback for missing file types
      debugPrint("Starting Deep Scan Fallback...");
      await _performDeepScan();
      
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

  Future<void> createPlaylist(String name) async {
    await storageService.createPlaylist(name);
    await _loadFromStorage();
  }

  Future<void> deletePlaylist(String name) async {
    await storageService.deletePlaylist(name);
    await _loadFromStorage();
  }

  Future<void> addToPlaylist(String playlistName, MediaModel media) async {
    await storageService.addToPlaylist(playlistName, media.id);
    await _loadFromStorage();
  }

  Future<void> addToPlaylistBatch(String playlistName, List<String> ids) async {
    for (final id in ids) {
      await storageService.addToPlaylist(playlistName, id);
    }
    await _loadFromStorage();
  }

  Future<void> removeFromPlaylist(String playlistName, MediaModel media) async {
    await storageService.removeFromPlaylist(playlistName, media.id);
    await _loadFromStorage();
  }

  List<MediaModel> getPlaylistMedia(String name) =>
      storageService.getPlaylistMedia(name);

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
      notifyListeners();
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
          artPath = await compute(_generateVideoThumbnail, {
            'videoPath': path,
            'thumbPath': thumbFile.path,
          });
        }
      }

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
      ));
    }
  }

  // Removed _crawlDirectory as it's replaced by compute(_findMediaFiles)
}
