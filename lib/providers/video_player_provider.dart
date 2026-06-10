import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';
import 'dart:async';
import '../models/media_model.dart';
import 'player_provider.dart';
import 'package:simple_pip_mode/simple_pip.dart';
import 'package:simple_pip_mode/aspect_ratio.dart' as pip;

enum VideoRepeatMode { none, one, all }

class VideoPlayerProvider extends ChangeNotifier {
  VideoPlayerController? _controller;
  MediaModel? _currentMedia;
  List<MediaModel> _playlist = [];
  int _currentIndex = -1;
  bool _shuffleMode = false;
  VideoRepeatMode _repeatMode = VideoRepeatMode.none;
  double _speed = 1.0;
  bool _isLocked = false;
  BoxFit _aspectRatio = BoxFit.contain;
  int? _sleepTimerMinutes;
  Timer? _sleepTimer;
  DateTime? _sleepTimerEndTime;
  bool _isMiniPlayer = false;

  VideoPlayerController? get controller => _controller;
  MediaModel? get currentMedia => _currentMedia;
  List<MediaModel> get playlist => _playlist;
  bool get isPlaying => _controller?.value.isPlaying ?? false;
  bool get isInitialized => _controller?.value.isInitialized ?? false;
  bool get shuffleMode => _shuffleMode;
  VideoRepeatMode get repeatMode => _repeatMode;
  double get speed => _speed;
  bool get isLocked => _isLocked;
  BoxFit get aspectRatio => _aspectRatio;
  int? get sleepTimerMinutes => _sleepTimerMinutes;
  Duration? get sleepTimerRemaining => _sleepTimerEndTime?.difference(DateTime.now());
  DateTime? get sleepTimerEndTime => _sleepTimerEndTime;
  bool get isMiniPlayer => _isMiniPlayer;
  bool get isBuffering => _controller?.value.isBuffering ?? false;

  void playMedia(MediaModel media, PlayerProvider audioPlayer, [List<MediaModel>? playlist]) {
    if (playlist != null) {
      _playlist = playlist;
      _currentIndex = _playlist.indexWhere((m) => m.id == media.id);
    } else if (_playlist.isEmpty) {
      _playlist = [media];
      _currentIndex = 0;
    } else {
       _currentIndex = _playlist.indexWhere((m) => m.id == media.id);
    }

    if (_currentMedia?.id == media.id && isInitialized) {
      _controller?.play();
      audioPlayer.pause();
      notifyListeners();
      return;
    }

    _playAtIndex(_currentIndex, audioPlayer);
  }

  void _playAtIndex(int index, PlayerProvider audioPlayer) {
    if (index < 0 || index >= _playlist.length) return;

    _currentIndex = index;
    final media = _playlist[_currentIndex];

    _controller?.pause();
    _controller?.dispose();
    _currentMedia = media;
    notifyListeners();

    final path = media.path;
    _controller = VideoPlayerController.file(File(path));
    _controller!.initialize().then((_) {
      _controller?.play();
      audioPlayer.pause();
      _updateAutoPip();
      notifyListeners();
    });

    _controller?.addListener(() {
      if (_controller == null) return;
      
      // Handle video end
      if (_controller!.value.position == _controller!.value.duration && isInitialized) {
        _handleVideoEnd(audioPlayer);
      }
      
      // Notify on significant state changes
      notifyListeners();
    });
  }

  void _handleVideoEnd(PlayerProvider audioPlayer) {
    if (_repeatMode == VideoRepeatMode.one) {
      _controller?.seekTo(Duration.zero);
      _controller?.play();
    } else if (_repeatMode == VideoRepeatMode.all || _currentIndex < _playlist.length - 1) {
      skipToNext(audioPlayer);
    } else {
      _controller?.pause();
    }
  }

  void skipToNext(PlayerProvider audioPlayer) {
    if (_playlist.isEmpty) return;

    int nextIndex;
    if (_shuffleMode) {
      nextIndex = (DateTime.now().millisecondsSinceEpoch) % _playlist.length;
    } else {
      nextIndex = (_currentIndex + 1) % _playlist.length;
    }
    
    _playAtIndex(nextIndex, audioPlayer);
  }

  void skipToPrevious(PlayerProvider audioPlayer) {
    if (_playlist.isEmpty) return;
    int prevIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
    _playAtIndex(prevIndex, audioPlayer);
  }

  void toggleShuffle() {
    _shuffleMode = !_shuffleMode;
    notifyListeners();
  }

  void toggleRepeat() {
    _repeatMode = VideoRepeatMode.values[(_repeatMode.index + 1) % VideoRepeatMode.values.length];
    notifyListeners();
  }

  void setSpeed(double speed) {
    _speed = speed;
    _controller?.setPlaybackSpeed(speed);
    notifyListeners();
  }

  void pause() {
    _controller?.pause();
    _updateAutoPip();
    notifyListeners();
  }

  void play() {
    _controller?.play();
    _updateAutoPip();
    notifyListeners();
  }

  void seekTo(Duration position) {
    _controller?.seekTo(position);
  }

  void setVolume(double volume) {
    _controller?.setVolume(volume);
  }

  void stop() {
    _controller?.pause();
    _controller?.dispose();
    _controller = null;
    _currentMedia = null;
    _playlist = [];
    _currentIndex = -1;
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepTimerMinutes = null;
    _sleepTimerEndTime = null;
    _isMiniPlayer = false;
    _updateAutoPip();
    notifyListeners();
  }

  void _updateAutoPip() async {
    if (!Platform.isAndroid) return;
    try {
      final isAvailable = await SimplePip.isAutoPipAvailable;
      if (!isAvailable) return;
      
      if (isPlaying && _controller != null) {
        final ratio = _controller!.value.aspectRatio;
        pip.AspectRatio pipRatio = (16, 9);
        if (ratio > 1.2) {
          pipRatio = (16, 9);
        } else if (ratio < 0.8) {
          pipRatio = (9, 16);
        } else {
          pipRatio = (1, 1);
        }
        await SimplePip().setAutoPipMode(
          aspectRatio: pipRatio,
          autoEnter: true,
        );
      } else {
        await SimplePip().setAutoPipMode(
          autoEnter: false,
        );
      }
    } catch (e) {
      debugPrint("AutoPiP error: $e");
    }
  }

  void toggleLock() {
    _isLocked = !_isLocked;
    notifyListeners();
  }

  void setAspectRatio(BoxFit fit) {
    _aspectRatio = fit;
    notifyListeners();
  }

  void setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    _sleepTimerMinutes = minutes;
    if (minutes != null) {
      _sleepTimerEndTime = DateTime.now().add(Duration(minutes: minutes));
      _sleepTimer = Timer(Duration(minutes: minutes), () {
        pause();
        _sleepTimerMinutes = null;
        _sleepTimer = null;
        _sleepTimerEndTime = null;
        notifyListeners();
      });
    } else {
      _sleepTimer = null;
      _sleepTimerEndTime = null;
    }
    notifyListeners();
  }

  void toggleMiniPlayer([bool? value]) {
    _isMiniPlayer = value ?? !_isMiniPlayer;
    notifyListeners();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
