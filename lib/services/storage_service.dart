import 'package:hive_flutter/hive_flutter.dart';
import '../models/media_model.dart';

class StorageService {
  static const String settingsBoxName = 'settings';
  static const String mediaBoxName = 'media';
  static const String recentBoxName = 'recent';
  static const String playlistsBoxName = 'playlists';

  late Box _settingsBox;
  late Box<MediaModel> _mediaBox;
  late Box<String> _recentBox;
  late Box<List<String>> _playlistsBox;

  bool _initialized = false;
  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MediaModelAdapter());
    }

    _settingsBox = await Hive.openBox(settingsBoxName);
    _mediaBox = await Hive.openBox<MediaModel>(mediaBoxName);
    _recentBox = await Hive.openBox<String>(recentBoxName);
    _playlistsBox = await Hive.openBox<List<String>>(playlistsBoxName);
    _initialized = true;
  }

  // Settings
  Future<void> setLastMediaId(String id) async =>
      await _settingsBox.put('lastMediaId', id);
  String? getLastMediaId() => _settingsBox.get('lastMediaId');

  Future<void> setLastTimestamp(int ms) async =>
      await _settingsBox.put('lastTimestamp', ms);
  int getLastTimestamp() => _settingsBox.get('lastTimestamp', defaultValue: 0);

  // Media (Metadata cache)
  Future<void> saveMedia(MediaModel media) async =>
      await _mediaBox.put(media.id, media);
  Future<void> saveAllMedia(List<MediaModel> mediaList) async {
    final Map<String, MediaModel> map = {for (var m in mediaList) m.id: m};
    await _mediaBox.putAll(map);
  }

  List<MediaModel> getAllMedia() => _mediaBox.values.toList();
  MediaModel? getMedia(String id) => _mediaBox.get(id);
  Future<void> deleteMedia(String id) async => await _mediaBox.delete(id);

  // Favorites
  List<MediaModel> getFavorites() =>
      _mediaBox.values.where((m) => m.isFavorite).toList();
  Future<void> toggleFavorite(String id) async {
    final media = _mediaBox.get(id);
    if (media != null) {
      media.isFavorite = !media.isFavorite;
      await media.save();
    }
  }

  // Recent
  Future<void> addRecent(String id) async {
    final list = _recentBox.values.toList();
    list.remove(id);
    list.insert(0, id);
    if (list.length > 50) list.removeLast();
    await _recentBox.clear();
    await _recentBox.addAll(list);

    // Also update play count and last played for the media
    final media = _mediaBox.get(id);
    if (media != null) {
      media.playCount++;
      media.lastPlayed = DateTime.now();
      await media.save();
    }
  }

  List<MediaModel> getRecentMedia() {
    final ids = _recentBox.values.toList();
    return ids.map((id) => _mediaBox.get(id)).whereType<MediaModel>().toList();
  }

  // Smart Playlists
  // Playlists
  Map<String, List<String>> getAllPlaylists() =>
      Map<String, List<String>>.from(_playlistsBox.toMap());

  Future<void> createPlaylist(String name) async {
    if (!_playlistsBox.containsKey(name)) {
      await _playlistsBox.put(name, []);
    }
  }

  Future<void> deletePlaylist(String name) async =>
      await _playlistsBox.delete(name);

  Future<void> addToPlaylist(String playlistName, String mediaId) async {
    final list = _playlistsBox.get(playlistName) ?? [];
    if (!list.contains(mediaId)) {
      list.add(mediaId);
      await _playlistsBox.put(playlistName, list);
    }
  }

  Future<void> removeFromPlaylist(String playlistName, String mediaId) async {
    final list = _playlistsBox.get(playlistName);
    if (list != null && list.contains(mediaId)) {
      list.remove(mediaId);
      await _playlistsBox.put(playlistName, list);
    }
  }

  List<MediaModel> getPlaylistMedia(String playlistName) {
    final ids = _playlistsBox.get(playlistName) ?? [];
    return ids.map((id) => _mediaBox.get(id)).whereType<MediaModel>().toList();
  }
}
