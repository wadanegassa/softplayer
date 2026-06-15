import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class VideoService {
  Player? _player;
  VideoController? _videoController;

  Player? get player => _player;
  VideoController? get videoController => _videoController;

  Future<void> init(String path) async {
    await dispose();
    final player = Player();
    _player = player;
    _videoController = VideoController(player);
    await player.open(Media('file://$path'));
  }

  Future<void> play() => _player?.play() ?? Future.value();
  Future<void> pause() => _player?.pause() ?? Future.value();
  Future<void> seek(Duration position) => _player?.seek(position) ?? Future.value();

  Future<void> dispose() async {
    await _player?.dispose();
    _player = null;
    _videoController = null;
  }
}
