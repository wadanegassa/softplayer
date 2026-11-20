import 'package:hive_flutter/hive_flutter.dart';
import '../models/media_model.dart';

class StorageService {
  static const String settingsBoxName = 'settings';
  static const String mediaBoxName = 'media';
  static const String recentBoxName = 'recent';
  static const String playlistsBoxName = 'playlists';
  static const String playlistsMetadataBoxName = 'playlists_metadata';

  late Box _settingsBox;
  late Box<MediaModel> _mediaBox;
  late Box<String> _recentBox;
  late Box<List<String>> _playlistsBox;
  late Box<bool> _playlistsMetadataBox;

  bool _initialized = false;
  final Map<String, MediaModel> _mediaCache = {};
  final Map<String, MediaModel> _pathCache = {};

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
    _playlistsMetadataBox = await Hive.openBox<bool>(playlistsMetadataBoxName);

    // Warm up the cache
    _mediaCache.clear();
    _pathCache.clear();
    for (var media in _mediaBox.values) {
      _mediaCache[media.id] = media;
      _pathCache[media.path] = media;
    }

    _initialized = true;
  }

  // Settings
  Future<void> setLastMediaId(String id) async =>
      await _settingsBox.put('lastMediaId', id);
  String? getLastMediaId() => _settingsBox.get('lastMediaId');

  Future<void> setLastTimestamp(int ms) async =>
      await _settingsBox.put('lastTimestamp', ms);
  int getLastTimestamp() => _settingsBox.get('lastTimestamp', defaultValue: 0);

  Future<void> setLastVideoId(String id) async =>
      await _settingsBox.put('lastVideoId', id);
  String? getLastVideoId() => _settingsBox.get('lastVideoId');

  Future<void> setLastVideoTimestamp(int ms) async =>
      await _settingsBox.put('lastVideoTimestamp', ms);
  int getLastVideoTimestamp() =>
      _settingsBox.get('lastVideoTimestamp', defaultValue: 0);

  Future<void> setLastPlayedWasVideo(bool isVideo) async =>
      await _settingsBox.put('lastPlayedWasVideo', isVideo);
  bool getLastPlayedWasVideo() =>
      _settingsBox.get('lastPlayedWasVideo', defaultValue: false);

  Future<void> setCrossfadeEnabled(bool enabled) async =>
      await _settingsBox.put('crossfadeEnabled', enabled);
  bool getCrossfadeEnabled() =>
      _settingsBox.get('crossfadeEnabled', defaultValue: false);

  Future<void> setCrossfadeSeconds(int seconds) async =>
      await _settingsBox.put('crossfadeSeconds', seconds);
  int getCrossfadeSeconds() =>
      _settingsBox.get('crossfadeSeconds', defaultValue: 3);

  Future<void> setGaplessEnabled(bool enabled) async =>
      await _settingsBox.put('gaplessEnabled', enabled);
  bool getGaplessEnabled() =>
      _settingsBox.get('gaplessEnabled', defaultValue: true);

  Future<void> setSortMode(String mode) async =>
      await _settingsBox.put('sortMode', mode);
  String? getSortMode() => _settingsBox.get('sortMode');

  Future<void> setPrimaryColor(int colorValue) async =>
      await _settingsBox.put('primaryColor', colorValue);
  int? getPrimaryColor() => _settingsBox.get('primaryColor');

  Future<void> setThemeMode(bool isDark) async =>
      await _settingsBox.put('isDarkTheme', isDark);
  bool? getThemeMode() => _settingsBox.get('isDarkTheme');

  Future<void> setGridView(bool isGrid) async =>
      await _settingsBox.put('isGridView', isGrid);
  bool? getGridView() => _settingsBox.get('isGridView');

  // Audio Effects
  Future<void> setBassBoostStrength(int strength) async =>
      await _settingsBox.put('bassBoostStrength', strength);
  int getBassBoostStrength() => _settingsBox.get('bassBoostStrength', defaultValue: 0);

  Future<void> setVirtualizerStrength(int strength) async =>
      await _settingsBox.put('virtualizerStrength', strength);
  int getVirtualizerStrength() => _settingsBox.get('virtualizerStrength', defaultValue: 0);

  // Media (Metadata cache)
  Future<void> saveMedia(MediaModel media) async {
    _mediaCache[media.id] = media;
    _pathCache[media.path] = media;
    await _mediaBox.put(media.id, media);
  }

  Future<void> saveAllMedia(List<MediaModel> mediaList) async {
    final Map<String, MediaModel> map = {for (var m in mediaList) m.id: m};
    _mediaCache.addAll(map);
    for (var m in mediaList) {
      _pathCache[m.path] = m;
    }
    await _mediaBox.putAll(map);
  }

  List<MediaModel> getAllMedia() => _mediaCache.values.toList();
  MediaModel? getMedia(String id) => _mediaCache[id];
  MediaModel? getMediaByPath(String path) => _pathCache[path];
  Future<void> deleteMedia(String id) async {
    final media = _mediaCache.remove(id);
    if (media != null) {
      _pathCache.remove(media.path);
    }
    await _mediaBox.delete(id);
  }

  // Favorites
  List<MediaModel> getFavorites() =>
      _mediaCache.values.where((m) => m.isFavorite).toList();
  Future<void> toggleFavorite(String id) async {
    final media = _mediaCache[id];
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
    final media = _mediaCache[id];
    if (media != null) {
      media.playCount++;
      media.lastPlayed = DateTime.now();
      await media.save();
    }
  }

  List<MediaModel> getRecentMedia() {
    final ids = _recentBox.values.toList();
    return ids.map((id) => _mediaCache[id]).whereType<MediaModel>().toList();
  }

  // Playlists
  Map<String, List<String>> getAllPlaylists() =>
      Map<String, List<String>>.from(_playlistsBox.toMap());

  Map<String, bool> getAllPlaylistsMetadata() =>
      Map<String, bool>.from(_playlistsMetadataBox.toMap());

  Future<void> createPlaylist(String name, bool isAudio) async {
    if (!_playlistsBox.containsKey(name)) {
      await _playlistsBox.put(name, []);
      await _playlistsMetadataBox.put(name, isAudio);
    }
  }

  Future<void> deletePlaylist(String name) async {
    await _playlistsBox.delete(name);
    await _playlistsMetadataBox.delete(name);
  }

  Future<void> addToPlaylist(String playlistName, String mediaId) async {
    final list = List<String>.from(_playlistsBox.get(playlistName) ?? []);
    if (!list.contains(mediaId)) {
      list.add(mediaId);
      await _playlistsBox.put(playlistName, list);
    }
  }

  Future<void> setPlaylist(String playlistName, List<String> ids) async {
    await _playlistsBox.put(playlistName, ids);
  }

  Future<void> removeFromPlaylist(String playlistName, String mediaId) async {
    final list = _playlistsBox.get(playlistName);
    if (list != null && list.contains(mediaId)) {
      final newList = List<String>.from(list);
      newList.remove(mediaId);
      await _playlistsBox.put(playlistName, newList);
    }
  }

  List<MediaModel> getPlaylistMedia(String playlistName) {
    final ids = _playlistsBox.get(playlistName) ?? [];
    return ids.map((id) => _mediaCache[id]).whereType<MediaModel>().toList();
  }
}
