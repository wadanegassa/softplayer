import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import '../models/media_model.dart';
import '../services/storage_service.dart';
import '../services/audio_handler.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';
import 'playlist_provider.dart';

// Top-level function for background queue preparation
List<MediaItem> _convertToMediaItems(List<Map<String, dynamic>> playlistMaps) {
  return playlistMaps.map((map) => MediaItem(
    id: map['path'] as String,
    album: map['album'] as String,
    title: map['title'] as String,
    artist: map['artist'] as String,
    duration: Duration(milliseconds: map['durationMs'] as int),
    artUri: map['artPath'] != null ? Uri.file(map['artPath'] as String) : null,
  )).toList();
}

class PlayerProvider with ChangeNotifier {
  final AudioHandler audioHandler;
  final StorageService storageService;

  SoftAudioHandler get _softAudioHandler => audioHandler as SoftAudioHandler;

  MediaModel? _currentMedia;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  AudioServiceRepeatMode _repeatMode = AudioServiceRepeatMode.none;
  bool _shuffleMode = false;
  double _speed = 1.0;
  double _volume = 1.0;
  DateTime? _sleepTimerEndTime;
  String? _lastPlaylistId;
  bool _equalizerEnabled = false;
  List<AndroidEqualizerBand> _equalizerBands = [];

  MediaModel? get currentMedia => _currentMedia;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  AudioServiceRepeatMode get repeatMode => _repeatMode;
  bool get shuffleMode => _shuffleMode;
  double get speed => _speed;
  double get volume => _volume;
  Duration? get sleepTimerRemaining => _sleepTimerEndTime?.difference(DateTime.now());
  bool get equalizerEnabled => _equalizerEnabled;
  List<AndroidEqualizerBand> get equalizerBands => _equalizerBands;

  PlayerProvider({required this.audioHandler, required this.storageService}) {
    _init();
  }

  void _init() {
    audioHandler.mediaItem.listen((item) {
      if (item != null) {
        _currentMedia = storageService.getMediaByPath(item.id) ?? MediaModel(
            id: item.id,
            title: item.title,
            artist: item.artist ?? 'Unknown',
            album: item.album ?? 'Unknown',
            path: item.id,
            durationMs: item.duration?.inMilliseconds ?? 0,
          );
        _duration = item.duration ?? Duration.zero;
        notifyListeners();
      }
    });

    audioHandler.playbackState.listen((state) {
      _isPlaying = state.playing;
      _repeatMode = state.repeatMode;
      _shuffleMode = state.shuffleMode == AudioServiceShuffleMode.all;
      _speed = state.speed;
      // We also update position here, but we will rely more on AudioService.position for continuous updates
      _position = state.updatePosition;
      notifyListeners();
    });

    // Listen to continuous position updates
    AudioService.position.listen((position) {
      // Only update if playing, and to avoid extremely high rebuild rates,
      // notify listeners only when the second change is significant (e.g., every second).
      // We use a local state check to avoid calling notifyListeners unnecessarily.
      if (_isPlaying) {
        if (position.inSeconds != _position.inSeconds) {
          _position = position;
          notifyListeners();
        }
      } else {
        // Still update if not playing (e.g., seeking while paused)
        if (position != _position) {
          _position = position;
          notifyListeners();
        }
      }
    });

    _initEqualizer();
  }

  Future<void> _initEqualizer() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      _equalizerEnabled = await _softAudioHandler.equalizer.enabled;
      _equalizerBands = (await _softAudioHandler.equalizer.parameters).bands;
      notifyListeners();
    }
  }

  Future<void> play() => audioHandler.play();
  Future<void> pause() => audioHandler.pause();
  Future<void> seek(Duration pos) => audioHandler.seek(pos);
  Future<void> skipToNext() => audioHandler.skipToNext();
  Future<void> skipToPrevious() => audioHandler.skipToPrevious();
  Future<void> setSpeed(double speed) => audioHandler.setSpeed(speed);

  Future<void> setVolume(double volume) async {
    _volume = volume;
    await _softAudioHandler.setVolume(volume);
    notifyListeners();
  }

  Timer? _sleepTimer;

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    
    if (duration == null) {
      _sleepTimerEndTime = null;
    } else {
      _sleepTimerEndTime = DateTime.now().add(duration);
      _sleepTimer = Timer(duration, () {
        if (_sleepTimerEndTime != null && DateTime.now().isAfter(_sleepTimerEndTime!)) {
          pause();
          setSleepTimer(null);
        }
      });
    }
    notifyListeners();
  }

  Future<void> stop() async {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _currentMedia = null;
    _isPlaying = false;
    notifyListeners();
    await audioHandler.stop();
  }

  Future<void> toggleFavorite(PlaylistProvider playlistProvider) async {
    if (_currentMedia == null) return;
    
    // Optimistic UI update
    final newFavoriteStatus = !_currentMedia!.isFavorite;
    _currentMedia = MediaModel(
      id: _currentMedia!.id,
      title: _currentMedia!.title,
      artist: _currentMedia!.artist,
      album: _currentMedia!.album,
      path: _currentMedia!.path,
      artPath: _currentMedia!.artPath,
      durationMs: _currentMedia!.durationMs,
      isVideo: _currentMedia!.isVideo,
      isFavorite: newFavoriteStatus,
      playCount: _currentMedia!.playCount,
      lastPlayed: _currentMedia!.lastPlayed,
    );
    notifyListeners();

    // Call the actual provider to persist
    await playlistProvider.toggleFavorite(MediaModel(
      id: _currentMedia!.id,
      title: _currentMedia!.title,
      artist: _currentMedia!.artist,
      album: _currentMedia!.album,
      path: _currentMedia!.path,
      artPath: _currentMedia!.artPath,
      durationMs: _currentMedia!.durationMs,
      isVideo: _currentMedia!.isVideo,
      isFavorite: !newFavoriteStatus, // Original status for toggle
      playCount: _currentMedia!.playCount,
      lastPlayed: _currentMedia!.lastPlayed,
    ));
  }

  Future<void> toggleRepeat() async {
    final newMode = _repeatMode == AudioServiceRepeatMode.none
        ? AudioServiceRepeatMode.all
        : (_repeatMode == AudioServiceRepeatMode.all
              ? AudioServiceRepeatMode.one
              : AudioServiceRepeatMode.none);
    await audioHandler.setRepeatMode(newMode);
  }

  Future<void> toggleShuffle() async {
    final newMode = _shuffleMode
        ? AudioServiceShuffleMode.none
        : AudioServiceShuffleMode.all;
    await audioHandler.setShuffleMode(newMode);
  }

  Future<void> toggleEqualizer(bool enabled) async {
    _equalizerEnabled = enabled;
    await _softAudioHandler.setEqualizerEnabled(enabled);
    notifyListeners();
  }

  Future<void> setBandGain(int index, double gain) async {
    await _softAudioHandler.setEqualizerBandGain(index, gain);
    notifyListeners();
  }

  Future<void> playMedia(MediaModel media, List<MediaModel> playlist) async {
    if (playlist.isEmpty) return;

    try {
      // Fingerprint the playlist to avoid redundant Isolate processing
      // Usually, length + first item path + last item path is a very fast fingerprint.
      final playlistId = "${playlist.length}_${playlist.first.path}_${playlist.last.path}";
      
      if (_lastPlaylistId != playlistId) {
        // Offload conversion to background isolate ONLY if the playlist changed
        // We convert to Maps because MediaModel (HiveObject) is not sendable across isolates
        final playlistMaps = playlist.map((m) => m.toMap()).toList();
        final mediaItems = await compute(_convertToMediaItems, playlistMaps);
        await audioHandler.updateQueue(mediaItems);
        _lastPlaylistId = playlistId;
      }

      // Fast index lookup in the handler's queue
      final index = playlist.indexWhere((m) => m.path == media.path);
      if (index != -1) {
        await audioHandler.skipToQueueItem(index);
        await storageService.setLastMediaId(media.id);
        await storageService.addRecent(media.id);
      }
    } catch (e) {
      debugPrint("Error in playMedia: $e");
      _lastPlaylistId = null; // Reset on error
    }
  }
}
