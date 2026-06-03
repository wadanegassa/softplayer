import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class SoftAudioHandler extends BaseAudioHandler with SeekHandler {
  final _equalizer = AndroidEqualizer();
  late final AudioPlayer _player;
  final _playlist = ConcatenatingAudioSource(children: []);

  SoftAudioHandler() {
    _player = AudioPlayer(
      audioPipeline: AudioPipeline(
        androidAudioEffects: [_equalizer],
      ),
    );
    _init();
  }

  void _init() {
    initPlayer();
    
    // Broadcast playback state on every playback event
    _player.playbackEventStream.listen((event) {
      _broadcastState();
    });

    // Also broadcast state on play/pause changes to ensure controls update immediately
    _player.playingStream.listen((playing) {
      _broadcastState();
    });

    // Broadcast position only if significant (e.g., every 500ms or on seek)
    // Actually, we don't need to broadcast position manually every tick if playbackState
    // includes a timestamp and speed, audio_service can estimate position.
    // But for UI accuracy, we'll throttle it.
    _player.positionStream.listen((position) {
      if (!_player.playing) {
        _broadcastState(); // Broadcast on seek while paused
      }
    });

    // Use a periodic timer for state updates when playing to reduce message passing
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (_player.playing) {
        _broadcastState();
      }
    });

    // Watch for track changes
    _player.currentIndexStream.listen((index) {
      if (index != null && index < queue.value.length) {
        mediaItem.add(queue.value[index]);
      }
    });
  }

  void _broadcastState() {
    playbackState.add(_transformEvent());
  }

  @override
  Future<void> addQueueItems(List<MediaItem> mediaItems) async {
    final audioSources = mediaItems.map(_createAudioSource).toList();
    await _playlist.addAll(audioSources);
    final newQueue = queue.value..addAll(mediaItems);
    queue.add(newQueue);
  }

  @override
  Future<void> addQueueItem(MediaItem mediaItem) async {
    final audioSource = _createAudioSource(mediaItem);
    await _playlist.add(audioSource);
    final newQueue = queue.value..add(mediaItem);
    queue.add(newQueue);
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    await _playlist.removeAt(index);
    final newQueue = queue.value..removeAt(index);
    queue.add(newQueue);
  }

  @override
  Future<void> updateQueue(List<MediaItem> queue) async {
    try {
      // REDUNDANCY CHECK: Compare the new queue with the current one.
      // Rebuilding a ConcatenatingAudioSource with hundreds of items is expensive.
      if (this.queue.value.length == queue.length) {
        bool isSame = true;
        for (int i = 0; i < queue.length; i++) {
          if (this.queue.value[i].id != queue[i].id) {
            isSame = false;
            break;
          }
        }
        if (isSame) return; // Skip update if the queue is identical
      }

      this.queue.add(queue);
      await _playlist.clear();
      final audioSources = queue.map(_createAudioSource).toList();
      await _playlist.addAll(audioSources);
    } catch (e) {
      debugPrint("Error updating queue: $e");
    }
  }

  AudioSource _createAudioSource(MediaItem item) {
    if (item.id.startsWith('http')) {
      return AudioSource.uri(Uri.parse(item.id), tag: item);
    }
    String path = item.id;
    if (path.startsWith('file://')) {
      path = path.replaceFirst('file://', '');
    }
    return AudioSource.uri(Uri.file(path), tag: item);
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() => _player.seekToNext();

  @override
  Future<void> skipToPrevious() => _player.seekToPrevious();

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    try {
      await _player.seek(Duration.zero, index: index);
      if (_player.currentIndex == index) {
        mediaItem.add(queue.value[index]);
      }
      if (!_player.playing) {
        await _player.play();
      }
    } catch (e) {
      debugPrint("Error skipping to queue item: $e");
    }
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    LoopMode loop = LoopMode.off;
    switch (repeatMode) {
      case AudioServiceRepeatMode.none:
        loop = LoopMode.off;
        break;
      case AudioServiceRepeatMode.one:
        loop = LoopMode.one;
        break;
      case AudioServiceRepeatMode.all:
      case AudioServiceRepeatMode.group:
        loop = LoopMode.all;
        break;
    }
    await _player.setLoopMode(loop);
    _broadcastState();
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final bool enable = shuffleMode == AudioServiceShuffleMode.all;
    await _player.setShuffleModeEnabled(enable);
    _broadcastState();
  }

  @override
  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    _broadcastState();
  }

  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume);
    _broadcastState();
  }

  AndroidEqualizer get equalizer => _equalizer;

  Future<void> setEqualizerEnabled(bool enabled) async {
    await _equalizer.setEnabled(enabled);
    _broadcastState();
  }

  Future<void> setEqualizerBandGain(int bandIndex, double gain) async {
    final bands = (await _equalizer.parameters).bands;
    if (bandIndex >= 0 && bandIndex < bands.length) {
      await bands[bandIndex].setGain(gain);
    }
  }

  Future<void> initPlayer() async {
    try {
      await _player.setAudioSource(_playlist);
    } catch (e) {
      debugPrint("Error initializing player: $e");
    }
  }

  PlaybackState _transformEvent() {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
        MediaAction.skipToNext,
        MediaAction.skipToPrevious,
        MediaAction.setRepeatMode,
        MediaAction.setShuffleMode,
        MediaAction.play,
        MediaAction.pause,
        MediaAction.playPause,
        MediaAction.stop,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState] ?? AudioProcessingState.idle,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _player.currentIndex,
      shuffleMode: _player.shuffleModeEnabled
          ? AudioServiceShuffleMode.all
          : AudioServiceShuffleMode.none,
      repeatMode: {
        LoopMode.off: AudioServiceRepeatMode.none,
        LoopMode.one: AudioServiceRepeatMode.one,
        LoopMode.all: AudioServiceRepeatMode.all,
      }[_player.loopMode] ?? AudioServiceRepeatMode.none,
    );
  }
}
