import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';
import '../models/media_model.dart';
import 'player_provider.dart';

class VideoPlayerProvider extends ChangeNotifier {
  VideoPlayerController? _controller;
  MediaModel? _currentMedia;

  VideoPlayerController? get controller => _controller;
  MediaModel? get currentMedia => _currentMedia;
  bool get isPlaying => _controller?.value.isPlaying ?? false;
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  void playMedia(MediaModel media, PlayerProvider audioPlayer) {
    if (_currentMedia?.id == media.id && isInitialized) {
      _controller?.play();
      audioPlayer.pause();
      notifyListeners();
      return;
    }

    _controller?.pause();
    _controller?.dispose();
    _currentMedia = media;
    notifyListeners();

    _controller = VideoPlayerController.file(File(media.path))
      ..initialize().then((_) {
        _controller?.play();
        audioPlayer.pause();
        notifyListeners();
      });

    _controller?.addListener(() {
      notifyListeners();
    });
  }

  void pause() {
    _controller?.pause();
    notifyListeners();
  }

  void play() {
    _controller?.play();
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
    notifyListeners();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
