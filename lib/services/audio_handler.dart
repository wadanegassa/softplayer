import 'package:flutter/foundation.dart';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class SoftAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  final _playlist = ConcatenatingAudioSource(children: []);

  StreamSubscription<PlaybackState>? _playbackStateSubscription;

  SoftAudioHandler() {
    _init();
  }

  void _init() {
    initPlayer();
    // Broadcast playback state safely using listen instead of pipe
    _playbackStateSubscription = _player.playbackEventStream
        .map(_transformEvent)
        .listen((state) {
      playbackState.add(state);
    });

    // Watch for track changes
    _player.currentIndexStream.listen((index) {
      if (index != null && index < queue.value.length) {
        mediaItem.add(queue.value[index]);
      }
    });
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
    await _playbackStateSubscription?.cancel();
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
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final bool enable = shuffleMode == AudioServiceShuffleMode.all;
    await _player.setShuffleModeEnabled(enable);
  }

  Future<void> initPlayer() async {
    try {
      await _player.setAudioSource(_playlist);
    } catch (e) {
      debugPrint("Error initializing player: $e");
    }
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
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
      },
      // androidCompactControlIndices: const [0, 1, 2], // Renamed/Removed based on version
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
      shuffleMode: _player.shuffleModeEnabled
          ? AudioServiceShuffleMode.all
          : AudioServiceShuffleMode.none,
      repeatMode: const {
        LoopMode.off: AudioServiceRepeatMode.none,
        LoopMode.one: AudioServiceRepeatMode.one,
        LoopMode.all: AudioServiceRepeatMode.all,
      }[_player.loopMode]!,
    );
  }
}
