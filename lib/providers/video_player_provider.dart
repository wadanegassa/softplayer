import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'dart:io';
import 'dart:async';
import '../models/media_model.dart';
import 'player_provider.dart';
import 'package:simple_pip_mode/simple_pip.dart';
import 'package:simple_pip_mode/aspect_ratio.dart' as pip;

enum VideoRepeatMode { none, one, all }

class VideoPlayerProvider extends ChangeNotifier with WidgetsBindingObserver {
  Player? _player;
  VideoController? _videoController;
  MediaModel? _currentMedia;
  List<MediaModel> _playlist = [];
  int _currentIndex = -1;
  bool _shuffleMode = false;
  List<int> _shuffleOrder = [];
  int _shuffleIndex = -1;
  VideoRepeatMode _repeatMode = VideoRepeatMode.none;
  double _speed = 1.0;
  bool _isLocked = false;
  BoxFit _aspectRatio = BoxFit.contain;
  int? _sleepTimerMinutes;
  Timer? _sleepTimer;
  DateTime? _sleepTimerEndTime;
  bool _isMiniPlayer = false;

  VideoPlayerProvider() {
    WidgetsBinding.instance.addObserver(this);
  }

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isPlaying = false;
  bool _isBuffering = false;
  int _videoWidth = 0;
  int _videoHeight = 0;
  bool _hasError = false;
  String? _errorMessage;

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration>? _durationSub;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<bool>? _bufferingSub;
  StreamSubscription<int?>? _widthSub;
  StreamSubscription<int?>? _heightSub;
  StreamSubscription<void>? _completedSub;
  StreamSubscription<String>? _errorSub;

  Player? get player => _player;
  VideoController? get videoController => _videoController;
  MediaModel? get currentMedia => _currentMedia;
  List<MediaModel> get playlist => _playlist;
  bool get isPlaying => _isPlaying;
  bool get isInitialized => _player != null && _duration > Duration.zero;
  bool get shuffleMode => _shuffleMode;
  VideoRepeatMode get repeatMode => _repeatMode;
  double get speed => _speed;
  bool get isLocked => _isLocked;
  BoxFit get aspectRatio => _aspectRatio;
  int? get sleepTimerMinutes => _sleepTimerMinutes;
  Duration? get sleepTimerRemaining =>
      _sleepTimerEndTime?.difference(DateTime.now());
  DateTime? get sleepTimerEndTime => _sleepTimerEndTime;
  bool get isMiniPlayer => _isMiniPlayer;
  bool get isBuffering => _isBuffering;
  Duration get position => _position;
  Duration get duration => _duration;
  double get videoAspectRatio =>
      _videoHeight > 0 ? _videoWidth / _videoHeight : 16 / 9;
  Size get videoSize =>
      Size(_videoWidth.toDouble(), _videoHeight.toDouble());
  bool get hasError => _hasError;
  String? get errorMessage => _errorMessage;

  void _setupPlayerListeners(Player player, PlayerProvider audioPlayer) {
    _cancelSubscriptions();

    _positionSub = player.stream.position.listen((pos) {
      _position = pos;
      notifyListeners();
    });

    _durationSub = player.stream.duration.listen((dur) {
      _duration = dur;
      notifyListeners();
    });

    _playingSub = player.stream.playing.listen((playing) {
      _isPlaying = playing;
      if (playing) {
        audioPlayer.pause();
      }
      notifyListeners();
    });

    _bufferingSub = player.stream.buffering.listen((buffering) {
      _isBuffering = buffering;
      notifyListeners();
    });

    _widthSub = player.stream.width.listen((w) {
      if (w != null) _videoWidth = w;
      notifyListeners();
    });

    _heightSub = player.stream.height.listen((h) {
      if (h != null) _videoHeight = h;
      notifyListeners();
    });

    _completedSub = player.stream.completed.listen((_) {
      _handleVideoEnd(audioPlayer);
    });

    _errorSub = player.stream.error.listen((error) {
      _hasError = true;
      _errorMessage = error;
      notifyListeners();
    });
  }

  void _cancelSubscriptions() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _playingSub?.cancel();
    _bufferingSub?.cancel();
    _widthSub?.cancel();
    _heightSub?.cancel();
    _completedSub?.cancel();
    _errorSub?.cancel();
    _positionSub = null;
    _durationSub = null;
    _playingSub = null;
    _bufferingSub = null;
    _widthSub = null;
    _heightSub = null;
    _completedSub = null;
    _errorSub = null;
  }

  void playMedia(MediaModel media, PlayerProvider audioPlayer,
      [List<MediaModel>? playlist]) {
    if (playlist != null) {
      _playlist = playlist;
      _currentIndex = _playlist.indexWhere((m) => m.id == media.id);
      if (_currentIndex < 0) {
        _playlist = [media, ..._playlist];
        _currentIndex = 0;
      }
    } else if (_playlist.isEmpty) {
      _playlist = [media];
      _currentIndex = 0;
    } else {
      _currentIndex = _playlist.indexWhere((m) => m.id == media.id);
      if (_currentIndex < 0) {
        _playlist = [media, ..._playlist];
        _currentIndex = 0;
      }
    }

    if (_currentMedia?.id == media.id && isInitialized) {
      _player?.play();
      audioPlayer.pause();
      notifyListeners();
      return;
    }

    _playAtIndex(_currentIndex, audioPlayer);
  }

  Future<void> _playAtIndex(int index, PlayerProvider audioPlayer) async {
    if (index < 0 || index >= _playlist.length) return;

    _currentIndex = index;
    final media = _playlist[_currentIndex];

    _player?.pause();
    _player?.dispose();
    _cancelSubscriptions();

    _currentMedia = media;
    _position = Duration.zero;
    _duration = Duration.zero;
    _isPlaying = false;
    _isBuffering = false;
    _videoWidth = 0;
    _videoHeight = 0;
    _hasError = false;
    _errorMessage = null;
    notifyListeners();

    final player = Player();
    _player = player;
    _videoController = VideoController(player);
    _setupPlayerListeners(player, audioPlayer);
    _updateAutoPip();

    audioPlayer.pause();
    await player.open(Media('file://${media.path}'));
    player.setRate(_speed);
    player.play();
  }

  void _handleVideoEnd(PlayerProvider audioPlayer) {
    if (_repeatMode == VideoRepeatMode.one) {
      _player?.seek(Duration.zero);
      _player?.play();
    } else if (_repeatMode == VideoRepeatMode.all || _shuffleMode) {
      skipToNext(audioPlayer);
    } else {
      _player?.pause();
    }
  }

  void skipToNext(PlayerProvider audioPlayer) {
    if (_playlist.isEmpty) return;

    int nextIndex;
    if (_shuffleMode) {
      if (_shuffleIndex + 1 >= _shuffleOrder.length) {
        if (_repeatMode == VideoRepeatMode.none) {
          _player?.pause();
          return;
        }
        _generateShuffleOrder();
      }
      nextIndex = _shuffleOrder[++_shuffleIndex];
    } else {
      nextIndex = _currentIndex + 1;
      if (nextIndex >= _playlist.length) {
        if (_repeatMode == VideoRepeatMode.none) {
          _player?.pause();
          return;
        }
        nextIndex = 0;
      }
    }

    _playAtIndex(nextIndex, audioPlayer);
  }

  void skipToPrevious(PlayerProvider audioPlayer) {
    if (_playlist.isEmpty) return;

    int prevIndex;
    if (_shuffleMode) {
      if (_shuffleIndex <= 0) {
        if (_repeatMode == VideoRepeatMode.none) return;
        _shuffleIndex = _shuffleOrder.length;
      }
      prevIndex = _shuffleOrder[--_shuffleIndex];
    } else {
      prevIndex = _currentIndex - 1;
      if (prevIndex < 0) {
        if (_repeatMode == VideoRepeatMode.none) return;
        prevIndex = _playlist.length - 1;
      }
    }

    _playAtIndex(prevIndex, audioPlayer);
  }

  void toggleShuffle() {
    _shuffleMode = !_shuffleMode;
    if (_shuffleMode) {
      _generateShuffleOrder();
    } else {
      _shuffleOrder = [];
      _shuffleIndex = -1;
    }
    notifyListeners();
  }

  void _generateShuffleOrder() {
    if (_playlist.isEmpty) return;
    _shuffleOrder = List.generate(_playlist.length, (i) => i)..shuffle();
    final currentPos = _shuffleOrder.indexOf(_currentIndex);
    if (currentPos >= 0) {
      _shuffleIndex = currentPos;
    } else {
      _shuffleOrder.insert(0, _currentIndex);
      _shuffleIndex = 0;
    }
  }

  void toggleRepeat() {
    _repeatMode = VideoRepeatMode
        .values[(_repeatMode.index + 1) % VideoRepeatMode.values.length];
    notifyListeners();
  }

  void setSpeed(double speed) {
    _speed = speed;
    _player?.setRate(speed);
    notifyListeners();
  }

  void pause() {
    _player?.pause();
    _updateAutoPip();
    if (Platform.isAndroid) {
      SimplePip().setIsPlaying(false);
    }
    notifyListeners();
  }

  void play() {
    _player?.play();
    _updateAutoPip();
    if (Platform.isAndroid) {
      SimplePip().setIsPlaying(true);
    }
    notifyListeners();
  }

  void seekTo(Duration position) {
    _position = position;
    _player?.seek(position);
    notifyListeners();
  }

  void setVolume(double volume) {
    _player?.setVolume(volume * 100.0);
  }

  void stop() {
    _player?.pause();
    _player?.dispose();
    _cancelSubscriptions();
    _player = null;
    _videoController = null;
    _currentMedia = null;
    _playlist = [];
    _currentIndex = -1;
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepTimerMinutes = null;
    _sleepTimerEndTime = null;
    _isMiniPlayer = false;
    _position = Duration.zero;
    _duration = Duration.zero;
    _isPlaying = false;
    _isBuffering = false;
    _videoWidth = 0;
    _videoHeight = 0;
    _hasError = false;
    _errorMessage = null;
    _updateAutoPip();
    notifyListeners();
  }

  void _updateAutoPip() async {
    if (!Platform.isAndroid) return;
    try {
      final isAvailable = await SimplePip.isAutoPipAvailable;
      if (!isAvailable) return;

      if (_isPlaying && _player != null) {
        final ratio = videoAspectRatio;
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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      if (Platform.isAndroid) {
        SimplePip().setIsPlaying(false);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _player?.dispose();
    _cancelSubscriptions();
    super.dispose();
  }
}
