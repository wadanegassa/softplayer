import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import '../models/media_model.dart';
import '../services/storage_service.dart';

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
  Map<String, List<String>> get playlists => _playlists;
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
    _isScanning = true;
    notifyListeners();

    try {
      final bool hasPermission = await _audioQuery.permissionsStatus();
      if (!hasPermission) {
        await _audioQuery.permissionsRequest();
      }

      // Query Songs
      final songs = await _audioQuery.querySongs(
        sortType: SongSortType.DATE_ADDED,
        orderType: OrderType.DESC_OR_GREATER,
        uriType: UriType.EXTERNAL,
      );

      final songModels = songs.map((song) {
        final existing = storageService.getMedia(song.id.toString());
        return MediaModel(
          id: song.id.toString(),
          title: song.title,
          artist: song.artist == '<unknown>'
              ? 'Unknown Artist'
              : (song.artist ?? 'Unknown Artist'),
          album: song.album == '<unknown>'
              ? 'Unknown Album'
              : (song.album ?? 'Unknown Album'),
          path: song.data,
          durationMs: song.duration ?? 0,
          isVideo: false,
          isFavorite: existing?.isFavorite ?? false,
          playCount: existing?.playCount ?? 0,
          lastPlayed: existing?.lastPlayed,
        );
      }).toList();

      _allMedia = songModels;

      // Query Videos
      final PermissionState ps = await PhotoManager.requestPermissionExtend();
      if (ps.isAuth) {
        final Directory appDocDir = await getApplicationDocumentsDirectory();
        final String thumbsPath = '${appDocDir.path}/video_thumbs';
        final Directory thumbsDir = Directory(thumbsPath);
        if (!await thumbsDir.exists()) {
          await thumbsDir.create(recursive: true);
        }

        final List<AssetPathEntity> videoPaths =
            await PhotoManager.getAssetPathList(type: RequestType.video);
        List<MediaModel> videoModels = [];
        for (final path in videoPaths) {
          if (path.isAll) {
            final int assetCount = await path.assetCountAsync;
            final List<AssetEntity> videos = await path.getAssetListRange(
              start: 0,
              end: assetCount,
            );

            for (final video in videos) {
              final existing = storageService.getMedia(video.id);
              final file = await video.file;
              if (file != null) {
                String? artPath;
                final thumbFile = File('$thumbsPath/${video.id}.jpg');
                if (await thumbFile.exists()) {
                  artPath = thumbFile.path;
                } else {
                  Uint8List? thumbData;
                  try {
                    thumbData = await video.thumbnailDataWithSize(
                      const ThumbnailSize(200, 200),
                    );
                  } catch (e) {
                    debugPrint('PhotoManager thumbnail error: $e');
                  }

                  if (thumbData == null) {
                    try {
                      thumbData = await VideoThumbnail.thumbnailData(
                        video: file.path,
                        imageFormat: ImageFormat.JPEG,
                        maxHeight: 200,
                        quality: 75,
                      );
                    } catch (e) {
                      debugPrint('VideoThumbnail fallback error: $e');
                    }
                  }

                  if (thumbData != null) {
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
            }
          }
        }
        _allMedia.addAll(videoModels);
      }

      await storageService.saveAllMedia(_allMedia);
    } catch (e) {
      debugPrint("Error scanning media: $e");
    }

    _isScanning = false;
    _loadFromStorage();
  }

  Future<void> toggleFavorite(MediaModel media) async {
    await storageService.toggleFavorite(media.id);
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
}
