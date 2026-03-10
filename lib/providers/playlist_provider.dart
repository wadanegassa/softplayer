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

Future<String?> _saveAudioThumbnail(Map<String, dynamic> args) async {
  final Uint8List thumbData = args['thumbData'];
  final String thumbPath = args['thumbPath'];
  try {
    final thumbFile = File(thumbPath);
    await thumbFile.writeAsBytes(thumbData);
    return thumbPath;
  } catch (e) {
    debugPrint('AudioThumbnail save error in Isolate: $e');
  }
  return null;
}

class PlaylistProvider with ChangeNotifier {
  final StorageService storageService;
  final OnAudioQuery _audioQuery = OnAudioQuery();

  List<MediaModel> _allMedia = [];
  Map<String, List<String>> _playlists = {};
  bool _isScanning = false;

  List<MediaModel> get allMedia => _allMedia;
  List<MediaModel> get audioMedia =>
      _allMedia.where((m) => !m.isVideo).toList();
  List<MediaModel> get videoMedia => _allMedia.where((m) => m.isVideo).toList();

  List<MediaModel> get favorites =>
      _allMedia.where((m) => m.isFavorite).toList();
  List<MediaModel> get audioFavorites =>
      _allMedia.where((m) => m.isFavorite && !m.isVideo).toList();
  List<MediaModel> get videoFavorites =>
      _allMedia.where((m) => m.isFavorite && m.isVideo).toList();

  Map<String, List<String>> get playlists => _playlists;

  // Getters for playlists filtered by content type
  Map<String, List<String>> get audioPlaylists {
    final Map<String, List<String>> result = {};
    _playlists.forEach((name, ids) {
      final audioCount = ids.where((id) {
        final media = storageService.getMedia(id);
        return media != null && !media.isVideo;
      }).length;
      if (audioCount > 0) result[name] = ids;
    });
    return result;
  }

  Map<String, List<String>> get videoPlaylists {
    final Map<String, List<String>> result = {};
    _playlists.forEach((name, ids) {
      final videoCount = ids.where((id) {
        final media = storageService.getMedia(id);
        return media != null && media.isVideo;
      }).length;
      if (videoCount > 0) result[name] = ids;
    });
    return result;
  }

  bool get isScanning => _isScanning;

  PlaylistProvider({required this.storageService}) {
    _loadFromStorage();
    scanMedia();
  }

  void _loadFromStorage() {
    _allMedia = storageService.getAllMedia();
    _playlists = storageService.getAllPlaylists();
    notifyListeners();
  }

  Future<void> scanMedia() async {
    if (_isScanning) return;
    _isScanning = true;
    notifyListeners();
    debugPrint("Starting media scan...");

    try {
      // 1. Permission Handling using permission_handler
      debugPrint("Checking and requesting permissions...");

      Map<Permission, PermissionStatus> statuses = await [
        Permission.storage,
        Permission.audio,
        Permission.videos,
        Permission.photos,
      ].request();

      debugPrint("Permission statuses: $statuses");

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

      List<MediaModel> songModels = [];
      for (final song in songs) {
        final existing = storageService.getMedia(song.id.toString());
        String? artPath = existing?.artPath;

        // If no artPath, try to fetch artwork
        if (artPath == null) {
          final thumbFile = File('$audioThumbsPath/${song.id}.jpg');
          if (await thumbFile.exists()) {
            artPath = thumbFile.path;
          } else {
            try {
              final Uint8List? thumbData = await _audioQuery.queryArtwork(
                song.id,
                ArtworkType.AUDIO,
                format: ArtworkFormat.JPEG,
                size: 400,
              );
              if (thumbData != null) {
                artPath = await compute(_saveAudioThumbnail, {
                  'thumbData': thumbData,
                  'thumbPath': thumbFile.path,
                });
              }
            } catch (e) {
              debugPrint('Error fetching artwork for song ${song.id}: $e');
            }
          }
        }

        songModels.add(MediaModel(
          id: song.id.toString(),
          title: song.title,
          artist: song.artist == '<unknown>'
              ? 'Unknown Artist'
              : (song.artist ?? 'Unknown Artist'),
          album: song.album == '<unknown>'
              ? 'Unknown Album'
              : (song.album ?? 'Unknown Album'),
          path: song.data,
          artPath: artPath,
          durationMs: song.duration ?? 0,
          isVideo: false,
          isFavorite: existing?.isFavorite ?? false,
          playCount: existing?.playCount ?? 0,
          lastPlayed: existing?.lastPlayed,
        ));
      }

      _allMedia = songModels;

      // 3. Video Query (photo_manager)
      debugPrint("Requesting photo_manager permission extension...");
      final PermissionState ps = await PhotoManager.requestPermissionExtend();
      debugPrint("PhotoManager permission state: $ps");

      if (ps.isAuth || ps == PermissionState.limited) {
        debugPrint("Querying video paths...");
        // Ensure photo_manager is initialized if needed, though it usually is auto-initialized.
        final List<AssetPathEntity> videoPaths =
            await PhotoManager.getAssetPathList(
              type: RequestType.video,
              filterOption: FilterOptionGroup(
                videoOption: const FilterOption(
                  durationConstraint: DurationConstraint(
                    min: Duration(seconds: 1),
                  ),
                ),
              ),
            );

        debugPrint("Found ${videoPaths.length} video paths.");

        List<MediaModel> videoModels = [];
        for (final path in videoPaths) {
          // Process both "All" and specific albums if needed,
          // but typically 'Recent' or 'All' is enough.
          if (path.isAll) {
            final int assetCount = await path.assetCountAsync;
            debugPrint("Processing 'All' video path with $assetCount assets.");

            // Fetch in batches if necessary, but here we fetch all for debugging.
            final List<AssetEntity> videos = await path.getAssetListRange(
              start: 0,
              end: assetCount,
            );

            final Directory appDocDir =
                await getApplicationDocumentsDirectory();
            final String thumbsPath = '${appDocDir.path}/video_thumbs';
            final Directory thumbsDir = Directory(thumbsPath);
            if (!await thumbsDir.exists()) {
              await thumbsDir.create(recursive: true);
            }

            for (final video in videos) {
              try {
                final existing = storageService.getMedia(video.id);
                final file = await video.file;
                if (file != null) {
                  debugPrint("Found video file: ${file.path}");
                  String? artPath;
                  final thumbFile = File('$thumbsPath/${video.id}.jpg');

                  if (await thumbFile.exists()) {
                    artPath = thumbFile.path;
                  } else {
                    Uint8List? thumbData;
                    try {
                      thumbData = await video.thumbnailDataWithSize(
                        const ThumbnailSize(400, 400),
                      );
                    } catch (e) {
                      debugPrint(
                        'PhotoManager thumbnail error for ${video.id}: $e',
                      );
                    }

                    if (thumbData == null) {
                      artPath = await compute(_generateVideoThumbnail, {
                        'videoPath': file.path,
                        'thumbPath': thumbFile.path,
                      });
                    } else {
                      await thumbFile.writeAsBytes(thumbData);
                      artPath = thumbFile.path;
                    }
                  }

                  videoModels.add(
                    MediaModel(
                      id: video.id,
                      title: video.title ?? 'Video ${video.id}',
                      artist: 'Local Video',
                      album: 'Videos',
                      path: file.path,
                      artPath: artPath,
                      durationMs: video.duration * 1000,
                      isVideo: true,
                      isFavorite: existing?.isFavorite ?? false,
                      playCount: existing?.playCount ?? 0,
                      lastPlayed: existing?.lastPlayed,
                    ),
                  );
                }
              } catch (e) {
                debugPrint("Error processing video asset ${video.id}: $e");
              }
            }
          }
        }
        debugPrint("Found ${videoModels.length} video models.");
        _allMedia.addAll(videoModels);
      } else {
        debugPrint("PhotoManager permission NOT authorized.");
      }

      debugPrint("Saving ${_allMedia.length} total media items to storage.");
      await storageService.saveAllMedia(_allMedia);
    } catch (e, stack) {
      debugPrint("CRITICAL Error scanning media: $e");
      debugPrint(stack.toString());
    }

    _isScanning = false;
    _loadFromStorage();
    debugPrint("Media scan complete.");
  }

  Future<void> toggleFavorite(MediaModel media) async {
    await storageService.toggleFavorite(media.id);
    _loadFromStorage();
  }

  Future<void> toggleFavoritesBatch(List<String> ids) async {
    for (final id in ids) {
      await storageService.toggleFavorite(id);
    }
    _loadFromStorage();
  }

  Future<void> createPlaylist(String name) async {
    await storageService.createPlaylist(name);
    _loadFromStorage();
  }

  Future<void> deletePlaylist(String name) async {
    await storageService.deletePlaylist(name);
    _loadFromStorage();
  }

  Future<void> addToPlaylist(String playlistName, MediaModel media) async {
    await storageService.addToPlaylist(playlistName, media.id);
    _loadFromStorage();
  }

  Future<void> addToPlaylistBatch(String playlistName, List<String> ids) async {
    for (final id in ids) {
      await storageService.addToPlaylist(playlistName, id);
    }
    _loadFromStorage();
  }

  Future<void> removeFromPlaylist(String playlistName, MediaModel media) async {
    await storageService.removeFromPlaylist(playlistName, media.id);
    _loadFromStorage();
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
      final media = _allMedia.firstWhere((m) => m.id == id);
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
}
