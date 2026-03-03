import 'package:video_player/video_player.dart';
import 'dart:io';

class VideoService {
  VideoPlayerController? _controller;

  VideoPlayerController? get controller => _controller;

  Future<void> init(String path) async {
    await dispose();
    _controller = VideoPlayerController.file(File(path));
    await _controller!.initialize();
  }

  Future<void> play() => _controller?.play() ?? Future.value();
  Future<void> pause() => _controller?.pause() ?? Future.value();
  Future<void> seek(Duration position) => _controller?.seekTo(position) ?? Future.value();

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }
}
