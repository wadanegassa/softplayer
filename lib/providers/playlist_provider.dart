import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../models/media_model.dart';
import '../services/storage_service.dart';

class PlaylistProvider with ChangeNotifier {
  final StorageService storageService;
  final OnAudioQuery _audioQuery = OnAudioQuery();

  List<MediaModel> _allMedia = [];
  Map<String, List<String>> _playlists = {};
  bool _isScanning = false;

  List<MediaModel> get allMedia => _allMedia;
  List<MediaModel> get audioMedia => _allMedia.where((m) => !m.isVideo).toList();
  List<MediaModel> get videoMedia => _allMedia.where((m) => m.isVideo).toList();
  List<MediaModel> get favorites => _allMedia.where((m) => m.isFavorite).toList();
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
          artist: song.artist == '<unknown>' ? 'Unknown Artist' : (song.artist ?? 'Unknown Artist'),
          album: song.album == '<unknown>' ? 'Unknown Album' : (song.album ?? 'Unknown Album'),
          path: song.data,
          durationMs: song.duration ?? 0,
          isVideo: false,
          isFavorite: existing?.isFavorite ?? false,
          playCount: existing?.playCount ?? 0,
          lastPlayed: existing?.lastPlayed,
        );
      }).toList();

      _allMedia = songModels;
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

  List<MediaModel> getPlaylistMedia(String name) => storageService.getPlaylistMedia(name);

  void filterMedia(String query) {
    if (query.isEmpty) {
      _loadFromStorage();
    } else {
      _allMedia = storageService.getAllMedia().where((m) => 
        m.title.toLowerCase().contains(query.toLowerCase()) || 
        m.artist.toLowerCase().contains(query.toLowerCase())
      ).toList();
      notifyListeners();
    }
  }
}
