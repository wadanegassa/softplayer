import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:media_kit/media_kit.dart';
import 'storage_service.dart';

class SoftAudioHandler extends BaseAudioHandler with SeekHandler {
  late final Player _player;
  final _playlistItems = <MediaItem>[];
  final StorageService? storageService;

  SoftAudioHandler({this.storageService}) {
    _player = Player();
    _init();
  }

  void _init() {
    _player.stream.playing.listen((playing) {
      _broadcastState();
    });

    _player.stream.position.listen((position) {
      if (!_player.state.playing) {
        _broadcastState();
      }
    });

    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (_player.state.playing) {
        _broadcastState();
      }
    });

    _player.stream.playlist.listen((playlist) {
      final index = playlist.index;
      if (index >= 0 && index < _playlistItems.length) {
        mediaItem.add(_playlistItems[index]);
      }
    });

    _player.stream.completed.listen((completed) {
      if (completed) {
        _broadcastState();
      }
    });

    _player.stream.duration.listen((duration) {
      _broadcastState();
    });

    _player.stream.error.listen((error) {
      debugPrint("AudioHandler player error: $error");
    });
  }

  @override
  Future<void> addQueueItems(List<MediaItem> mediaItems) async {
    _playlistItems.addAll(mediaItems);
    for (final item in mediaItems) {
      await _player.add(Media(_toFilePath(item.id)));
    }
    final newQueue = queue.value..addAll(mediaItems);
    queue.add(newQueue);
  }

  @override
  Future<void> addQueueItem(MediaItem mediaItem) async {
    _playlistItems.add(mediaItem);
    await _player.add(Media(_toFilePath(mediaItem.id)));
    final newQueue = queue.value..add(mediaItem);
    queue.add(newQueue);
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    if (index >= 0 && index < _playlistItems.length) {
      _playlistItems.removeAt(index);
      await _player.remove(index);
      final newQueue = List<MediaItem>.from(queue.value)..removeAt(index);
      queue.add(newQueue);
    }
  }

  @override
  Future<void> updateQueue(List<MediaItem> queue) async {
    // Only skip if the player is actively playing the same queue
    if (_player.state.playing && this.queue.value.length == queue.length) {
      bool isSame = true;
      for (int i = 0; i < queue.length; i++) {
        if (this.queue.value[i].id != queue[i].id) {
          isSame = false;
          break;
        }
      }
      if (isSame) return;
    }

    this.queue.add(queue);
    _playlistItems.clear();
    _playlistItems.addAll(queue);
    await _player.stop();

    if (queue.isEmpty) return;

    final medias = queue.map((item) => Media(_toFilePath(item.id))).toList();
    if (medias.length == 1) {
      await _player.open(medias.first, play: false);
    } else {
      await _player.open(Playlist(medias), play: false);
    }
  }

  String _toFilePath(String id) {
    if (id.startsWith('file://') ||
        id.startsWith('content://') ||
        id.startsWith('http://') ||
        id.startsWith('https://')) {
      return id;
    }
    return 'file://$id';
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() => _player.next();

  @override
  Future<void> skipToPrevious() => _player.previous();

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= _playlistItems.length) return;
    await _player.jump(index);
    if (index < queue.value.length) {
      mediaItem.add(queue.value[index]);
    }
    if (!_player.state.playing) {
      await _player.play();
    }
  }

  Future<void> moveQueueItem(int oldIndex, int newIndex) async {
    if (oldIndex < 0 ||
        oldIndex >= _playlistItems.length ||
        newIndex < 0 ||
        newIndex >= _playlistItems.length ||
        oldIndex == newIndex) {
      return;
    }
    final item = _playlistItems.removeAt(oldIndex);
    _playlistItems.insert(newIndex, item);
    final q = List<MediaItem>.from(queue.value);
    final moved = q.removeAt(oldIndex);
    q.insert(newIndex, moved);
    queue.add(q);
    try {
      await _player.move(oldIndex, newIndex);
    } catch (e) {
      debugPrint('moveQueueItem error: $e');
      // Fallback: rebuild playlist at current position
      final currentIndex = _player.state.playlist.index;
      final medias = _playlistItems.map((m) => Media(_toFilePath(m.id))).toList();
      final pos = _player.state.position;
      final wasPlaying = _player.state.playing;
      await _player.open(Playlist(medias, index: currentIndex.clamp(0, medias.length - 1)), play: false);
      await _player.seek(pos);
      if (wasPlaying) await _player.play();
    }
    _broadcastState();
  }

  Future<void> setGapless(bool enabled) async {
    try {
      final native = _player.platform;
      await (native as dynamic).setProperty(
        'gapless-audio',
        enabled ? 'yes' : 'no',
      );
    } catch (e) {
      debugPrint('setGapless error: $e');
    }
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    switch (repeatMode) {
      case AudioServiceRepeatMode.none:
        await _player.setPlaylistMode(PlaylistMode.none);
        break;
      case AudioServiceRepeatMode.one:
        await _player.setPlaylistMode(PlaylistMode.single);
        break;
      case AudioServiceRepeatMode.all:
      case AudioServiceRepeatMode.group:
        await _player.setPlaylistMode(PlaylistMode.loop);
        break;
    }
    _broadcastState();
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    await _player.setShuffle(shuffleMode == AudioServiceShuffleMode.all);
    _broadcastState();
  }

  @override
  Future<void> setSpeed(double speed) async {
    await _player.setRate(speed);
    _broadcastState();
  }

  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume * 100.0);
    _broadcastState();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    _playlistItems.clear();
    queue.add([]);
    await super.stop();
  }

  // --- Equalizer ---

  static const List<double> eqFrequencies = [
    31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000
  ];

  List<double> _eqGains = List.filled(10, 0.0);
  bool _eqEnabled = false;

  List<double> get eqGains => List.unmodifiable(_eqGains);
  bool get eqEnabled => _eqEnabled;

  Future<void> setEqBand(int index, double gain) async {
    if (index < 0 || index >= _eqGains.length) return;
    _eqGains[index] = gain.clamp(-20.0, 20.0);
    await _applyEq();
  }

  Future<void> setEqEnabled(bool enabled) async {
    _eqEnabled = enabled;
    await _applyEq();
  }

  Future<void> setEqPreset(List<double> gains) async {
    _eqGains = List.from(gains);
    _eqEnabled = true;
    await _applyEq();
  }

  Future<void> _applyEq() async {
    final allZero = _eqGains.every((g) => g == 0.0);
    if (!_eqEnabled || allZero) {
      try {
        final native = _player.platform;
        await (native as dynamic).setProperty('af', '');
      } catch (_) {}
      return;
    }

    final filters = _eqGains.asMap().entries.map((e) {
      final freq = eqFrequencies[e.key].toStringAsFixed(0);
      final gain = e.value.toStringAsFixed(1);
      return 'equalizer=f=$freq:w=0.5:g=$gain';
    }).join(',');

    try {
      final native = _player.platform;
      await (native as dynamic).setProperty('af', filters);
    } catch (e) {
      debugPrint("EQ apply error: $e");
    }
  }

  void _broadcastState() {
    playbackState.add(_transformEvent());
  }

  PlaybackState _transformEvent() {
    final state = _player.state;
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (state.playing) MediaControl.pause else MediaControl.play,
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
      processingState: AudioProcessingState.ready,
      playing: state.playing,
      updatePosition: state.position,
      bufferedPosition: state.buffer,
      speed: state.rate,
      queueIndex: state.playlist.index >= 0 ? state.playlist.index : null,
      shuffleMode: state.shuffle
          ? AudioServiceShuffleMode.all
          : AudioServiceShuffleMode.none,
      repeatMode: {
        PlaylistMode.none: AudioServiceRepeatMode.none,
        PlaylistMode.single: AudioServiceRepeatMode.one,
        PlaylistMode.loop: AudioServiceRepeatMode.all,
      }[state.playlistMode] ?? AudioServiceRepeatMode.none,
    );
  }
}
