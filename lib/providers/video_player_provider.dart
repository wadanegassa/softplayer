import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'dart:async';
import '../models/media_model.dart';
import '../services/storage_service.dart';
import 'player_provider.dart';
import 'package:simple_pip_mode/simple_pip.dart';
import 'package:simple_pip_mode/aspect_ratio.dart' as pip;

enum VideoRepeatMode { none, one, all }

class VideoPlayerProvider extends ChangeNotifier with WidgetsBindingObserver {
  final StorageService storageService;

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
  bool _isInSystemPip = false;
  bool _pipEnterInFlight = false;
  List<SubtitleTrack> _subtitleTracks = const [];
  SubtitleTrack? _activeSubtitle;
  List<String> _subtitleText = const [];
  Timer? _positionSaveTimer;
  bool _hasRestoredSession = false;
  Duration? _pendingSeek;
  bool _startPaused = false;
  late final SimplePip _pip;

  StreamSubscription<Tracks>? _tracksSub;
  StreamSubscription<Track>? _trackSub;
  StreamSubscription<List<String>>? _subtitleTextSub;

  VideoPlayerProvider({required this.storageService}) {
    WidgetsBinding.instance.addObserver(this);
    // Callbacks are wired via PipWidget in main.dart so only one SimplePip
    // method-channel handler is registered.
    _pip = SimplePip();
    _positionSaveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _persistPosition();
    });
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
  StreamSubscription<bool>? _completedSub;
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
  bool get isInSystemPip => _isInSystemPip;
  bool get isBuffering => _isBuffering;
  Duration get position => _position;
  Duration get duration => _duration;
  double get videoAspectRatio =>
      _videoHeight > 0 ? _videoWidth / _videoHeight : 16 / 9;
  Size get videoSize =>
      Size(_videoWidth.toDouble(), _videoHeight.toDouble());
  bool get hasError => _hasError;
  String? get errorMessage => _errorMessage;
  List<SubtitleTrack> get subtitleTracks => _subtitleTracks;
  SubtitleTrack? get activeSubtitle => _activeSubtitle;
  List<String> get subtitleText => _subtitleText;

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

    _tracksSub = player.stream.tracks.listen((tracks) {
      _subtitleTracks = tracks.subtitle;
      notifyListeners();
    });

    _trackSub = player.stream.track.listen((track) {
      _activeSubtitle = track.subtitle;
      notifyListeners();
    });

    _subtitleTextSub = player.stream.subtitle.listen((text) {
      _subtitleText = text;
      notifyListeners();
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
    _tracksSub?.cancel();
    _trackSub?.cancel();
    _subtitleTextSub?.cancel();
    _positionSub = null;
    _durationSub = null;
    _playingSub = null;
    _bufferingSub = null;
    _widthSub = null;
    _heightSub = null;
    _completedSub = null;
    _errorSub = null;
    _tracksSub = null;
    _trackSub = null;
    _subtitleTextSub = null;
  }

  void _persistPosition() {
    final media = _currentMedia;
    if (media == null) return;
    storageService.setLastVideoId(media.id);
    storageService.setLastVideoTimestamp(_position.inMilliseconds);
    storageService.setLastPlayedWasVideo(true);
  }

  Future<bool> restoreLastSession(
    List<MediaModel> library,
    PlayerProvider audioPlayer,
  ) async {
    if (_hasRestoredSession) return false;
    _hasRestoredSession = true;
    if (!storageService.getLastPlayedWasVideo()) return false;

    final id = storageService.getLastVideoId();
    if (id == null) return false;
    final media = storageService.getMedia(id) ??
        library.where((m) => m.id == id && m.isVideo).firstOrNull;
    if (media == null || !media.isVideo) return false;

    final playlist = library.where((m) => m.isVideo).toList();
    if (!playlist.any((m) => m.path == media.path)) {
      playlist.insert(0, media);
    }

    final stamp = storageService.getLastVideoTimestamp();
    if (stamp > 2000) {
      _pendingSeek = Duration(milliseconds: stamp);
    }
    _startPaused = true;
    playMedia(media, audioPlayer, playlist);
    toggleMiniPlayer(true);
    return true;
  }

  void playMedia(MediaModel media, PlayerProvider audioPlayer,
      [List<MediaModel>? playlist]) {
    // Fullscreen / new play should not leave a floating mini on top.
    _isMiniPlayer = false;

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
    _subtitleTracks = const [];
    _activeSubtitle = null;
    _subtitleText = const [];
    notifyListeners();

    final player = Player();
    _player = player;
    _videoController = VideoController(player);
    _setupPlayerListeners(player, audioPlayer);
    _updateAutoPip();

    audioPlayer.pause();
    await player.open(Media('file://${media.path}'));
    player.setRate(_speed);

    // Auto-load sidecar .srt next to the video if present.
    final srtPath = media.path.replaceAll(RegExp(r'\.[^.]+$'), '.srt');
    if (await File(srtPath).exists()) {
      await player.setSubtitleTrack(
        SubtitleTrack.uri('file://$srtPath', title: 'External SRT'),
      );
    } else {
      await player.setSubtitleTrack(SubtitleTrack.auto());
    }

    final pending = _pendingSeek;
    _pendingSeek = null;
    if (pending != null && pending > Duration.zero) {
      await player.seek(pending);
    }

    await storageService.setLastVideoId(media.id);
    await storageService.setLastPlayedWasVideo(true);
    await storageService.addRecent(media.id);

    if (_startPaused) {
      _startPaused = false;
      await player.pause();
    } else {
      player.play();
    }
  }

  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    await _player?.setSubtitleTrack(track);
    _activeSubtitle = track;
    notifyListeners();
  }

  Future<void> loadExternalSubtitle(String path) async {
    final track = SubtitleTrack.uri('file://$path', title: 'External');
    await setSubtitleTrack(track);
  }

  Future<void> disableSubtitles() async {
    await setSubtitleTrack(SubtitleTrack.no());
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
    _syncPipPlayingState(false);
    notifyListeners();
  }

  void play() {
    _player?.play();
    _syncPipPlayingState(true);
    notifyListeners();
  }

  Future<void> _syncPipPlayingState(bool playing) async {
    _updateAutoPip();
    if (!Platform.isAndroid) return;
    try {
      await _pip.setIsPlaying(playing);
    } catch (e) {
      debugPrint('PiP setIsPlaying error: $e');
    }
  }

  /// Enter Android system Picture-in-Picture (floats over other apps).
  Future<bool> enterSystemPip({bool force = false}) async {
    if (!Platform.isAndroid || _player == null) return false;
    if (_isInSystemPip || _pipEnterInFlight) return _isInSystemPip;
    try {
      if (!force) {
        final already = await SimplePip.isPipActivated;
        if (already) {
          _isInSystemPip = true;
          notifyListeners();
          return true;
        }
      }

      final available = await SimplePip.isPipAvailable;
      if (!available) return false;

      if (!_isPlaying) {
        _player?.play();
        _isPlaying = true;
      }

      final rational = _pipRational();
      final pip.AspectRatio pipRatio = (rational.$1, rational.$2);

      _pipEnterInFlight = true;
      await _pip.setAutoPipMode(
        aspectRatio: pipRatio,
        autoEnter: true,
      );
      await _pip.setIsPlaying(true);
      await _notifyNativePipOnLeave(true);
      final entered = await _pip.enterPipMode(aspectRatio: pipRatio);
      if (entered) {
        _isInSystemPip = true;
        if (!_isMiniPlayer) {
          _isMiniPlayer = true;
        }
        notifyListeners();
      }
      _pipEnterInFlight = false;
      return entered;
    } catch (e) {
      _pipEnterInFlight = false;
      debugPrint('enterSystemPip error: $e');
      return false;
    }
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
    _isInSystemPip = false;
    _pipEnterInFlight = false;
    _position = Duration.zero;
    _duration = Duration.zero;
    _isPlaying = false;
    _isBuffering = false;
    _videoWidth = 0;
    _videoHeight = 0;
    _hasError = false;
    _errorMessage = null;
    _subtitleTracks = const [];
    _activeSubtitle = null;
    _subtitleText = const [];
    _updateAutoPip();
    notifyListeners();
  }

  static const _pipChannel = MethodChannel('com.wadanegassa.softplayer/pip');

  (int, int) _pipRational() {
    final ratio = videoAspectRatio;
    if (ratio > 1.2) return (16, 9);
    if (ratio < 0.8) return (9, 16);
    return (1, 1);
  }

  Future<void> _notifyNativePipOnLeave(bool enabled) async {
    if (!Platform.isAndroid) return;
    final rational = _pipRational();
    try {
      await _pipChannel.invokeMethod('setEnterPipOnLeave', {
        'enabled': enabled,
        'width': rational.$1,
        'height': rational.$2,
      });
    } catch (e) {
      debugPrint('Native PiP flag error: $e');
    }
  }

  void _updateAutoPip() async {
    if (!Platform.isAndroid) return;
    final shouldPip = _isPlaying && _player != null;
    await _notifyNativePipOnLeave(shouldPip);

    try {
      final isAvailable = await SimplePip.isAutoPipAvailable;
      if (!isAvailable) return;

      if (shouldPip) {
        final rational = _pipRational();
        await _pip.setAutoPipMode(
          aspectRatio: (rational.$1, rational.$2),
          autoEnter: true,
        );
      } else {
        await _pip.setAutoPipMode(
          autoEnter: false,
        );
      }
    } catch (e) {
      debugPrint("AutoPiP error: $e");
    }
  }

  void onSystemPipEntered() {
    _isInSystemPip = true;
    _pipEnterInFlight = false;
    if (!_isMiniPlayer) _isMiniPlayer = true;
    notifyListeners();
  }

  void onSystemPipExited() {
    _isInSystemPip = false;
    _pipEnterInFlight = false;
    notifyListeners();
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
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _persistPosition();
    }
    if (!Platform.isAndroid) return;

    // Rely on native onUserLeaveHint + setAutoPipMode for Home/Recents.
    // Force-enter only on Android 8–11 (API 26–30) as a fallback.
    if (state == AppLifecycleState.paused) {
      if (_isPlaying &&
          _player != null &&
          !_isInSystemPip &&
          !_pipEnterInFlight) {
        _enterPipOnOldAndroidIfNeeded();
      }
    } else if (state == AppLifecycleState.resumed) {
      // Leaving system PiP returns to resumed; clear flags so mini can show.
      if (_isInSystemPip) {
        _isInSystemPip = false;
        _pipEnterInFlight = false;
        notifyListeners();
      }
    } else if (state == AppLifecycleState.detached) {
      _persistPosition();
      _pip.setIsPlaying(false);
      _notifyNativePipOnLeave(false);
    }
  }

  Future<void> _enterPipOnOldAndroidIfNeeded() async {
    try {
      final sdk = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
      if (sdk >= 31) return; // auto-enter handles this
      await enterSystemPip();
    } catch (e) {
      debugPrint('Legacy PiP enter error: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _positionSaveTimer?.cancel();
    _persistPosition();
    _player?.dispose();
    _cancelSubscriptions();
    super.dispose();
  }
}
