import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import '../models/media_model.dart';
import '../services/storage_service.dart';
import '../services/audio_handler.dart';
import 'playlist_provider.dart';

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

  MediaModel? get currentMedia => _currentMedia;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  AudioServiceRepeatMode get repeatMode => _repeatMode;
  bool get shuffleMode => _shuffleMode;
  double get speed => _speed;
  double get volume => _volume;
  Duration? get sleepTimerRemaining => _sleepTimerEndTime?.difference(DateTime.now());

  PlayerProvider({required this.audioHandler, required this.storageService}) {
    _init();
  }

  void _init() {
    audioHandler.mediaItem.listen((item) {
      if (item != null) {
        _currentMedia = storageService.getAllMedia().firstWhere(
          (m) => m.path == item.id,
          orElse: () => MediaModel(
            id: item.id,
            title: item.title,
            artist: item.artist ?? 'Unknown',
            album: item.album ?? 'Unknown',
            path: item.id,
            durationMs: item.duration?.inMilliseconds ?? 0,
          ),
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
      // it's generally fine to rebuild for slider updates when position changes.
      // AudioService.position stream emits frequently.
      if (_isPlaying && position != _position) {
        _position = position;
        notifyListeners();
      }
    });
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

  Future<void> playMedia(MediaModel media, List<MediaModel> playlist) async {
    if (playlist.isEmpty) return;

    final mediaItems = playlist
        .map(
          (m) => MediaItem(
            id: m.path,
            album: m.album,
            title: m.title,
            artist: m.artist,
            duration: m.duration,
            artUri: m.artPath != null ? Uri.file(m.artPath!) : null,
          ),
        )
        .toList();

    try {
      await audioHandler.updateQueue(mediaItems);

      final index = playlist.indexWhere((m) => m.path == media.path);
      if (index != -1) {
        await audioHandler.skipToQueueItem(index);
        await storageService.setLastMediaId(media.id);
        await storageService.addRecent(media.id);
      }
    } catch (e) {
      debugPrint("Error in playMedia: $e");
    }
  }
}
