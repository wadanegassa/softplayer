import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import '../models/media_model.dart';
import '../services/storage_service.dart';

class PlayerProvider with ChangeNotifier {
  final AudioHandler audioHandler;
  final StorageService storageService;

  MediaModel? _currentMedia;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  AudioServiceRepeatMode _repeatMode = AudioServiceRepeatMode.none;
  bool _shuffleMode = false;
  double _speed = 1.0;
  DateTime? _sleepTimerEndTime;

  MediaModel? get currentMedia => _currentMedia;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  AudioServiceRepeatMode get repeatMode => _repeatMode;
  bool get shuffleMode => _shuffleMode;
  double get speed => _speed;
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
      _position = state.updatePosition;
      _repeatMode = state.repeatMode;
      _shuffleMode = state.shuffleMode == AudioServiceShuffleMode.all;
      _speed = state.speed;
      notifyListeners();
    });
  }

  Future<void> play() => audioHandler.play();
  Future<void> pause() => audioHandler.pause();
  Future<void> seek(Duration pos) => audioHandler.seek(pos);
  Future<void> skipToNext() => audioHandler.skipToNext();
  Future<void> skipToPrevious() => audioHandler.skipToPrevious();
  Future<void> setSpeed(double speed) => audioHandler.setSpeed(speed);

  void setSleepTimer(Duration? duration) {
    if (duration == null) {
      _sleepTimerEndTime = null;
    } else {
      _sleepTimerEndTime = DateTime.now().add(duration);
      Future.delayed(duration, () {
        if (_sleepTimerEndTime != null && DateTime.now().isAfter(_sleepTimerEndTime!)) {
          pause();
          setSleepTimer(null);
        }
      });
    }
    notifyListeners();
  }

  Future<void> stop() async {
    _currentMedia = null;
    _isPlaying = false;
    notifyListeners();
    await audioHandler.stop();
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

    await audioHandler.updateQueue(mediaItems);

    // Find the index by ID (path) instead of object reference
    final index = playlist.indexWhere((m) => m.id == media.id);
    if (index != -1) {
      await audioHandler.skipToQueueItem(index);

      await storageService.setLastMediaId(media.id);
      await storageService.addRecent(media.id);
    }
  }
}
