import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import '../providers/video_player_provider.dart';
import '../widgets/glass_container.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:flutter_animate/flutter_animate.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  bool _showControls = true;
  Timer? _hideTimer;
  double _volume = 1.0;
  double _brightness = 0.5;
  bool _isLandscape = true;
  bool _showHud = false;
  String _hudType = ""; // "volume" or "brightness"
  double _hudValue = 0.0;
  Timer? _hudTimer;

  @override
  void initState() {
    super.initState();
    _setLandscape();
    _getInitialBrightness();
    _startHideTimer();
  }

  Future<void> _setLandscape() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  Future<void> _getInitialBrightness() async {
    try {
      _brightness = await ScreenBrightness().application;
    } catch (e) {
      _brightness = 0.5;
    }
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _hudTimer?.cancel();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _showHudOverlay(String type, double value) {
    _hudTimer?.cancel();
    setState(() {
      _showHud = true;
      _hudType = type;
      _hudValue = value;
    });
    _hudTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showHud = false);
    });
  }

  void _toggleOrientation() {
    setState(() {
      _isLandscape = !_isLandscape;
      if (_isLandscape) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      } else {
        SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final videoProvider = context.watch<VideoPlayerProvider>();
    final controller = videoProvider.controller;

    if (controller == null || !videoProvider.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xffccff00)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        onDoubleTapDown: (details) {
          final width = MediaQuery.of(context).size.width;
          if (details.globalPosition.dx < width / 2) {
            videoProvider.seekTo(
              controller.value.position - const Duration(seconds: 10),
            );
          } else {
            videoProvider.seekTo(
              controller.value.position + const Duration(seconds: 10),
            );
          }
          setState(() => _showControls = true);
          _startHideTimer();
        },
        onVerticalDragUpdate: (details) {
          final width = MediaQuery.of(context).size.width;
          if (details.globalPosition.dx > width / 2) {
            // Volume control on right side
            setState(() {
              _volume = (_volume - details.delta.dy / 100).clamp(0.0, 1.0);
              videoProvider.setVolume(_volume);
              _showHudOverlay("volume", _volume);
            });
          } else {
            // Brightness control on left side
            setState(() {
              _brightness = (_brightness - details.delta.dy / 100).clamp(
                0.0,
                1.0,
              );
              try {
                ScreenBrightness().setApplicationScreenBrightness(_brightness);
              } catch (_) {
                // Ignore error if not supported
              }
              _showHudOverlay("brightness", _brightness);
            });
          }
        },
        child: Stack(
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            ),
            // Software Brightness Overlay
            IgnorePointer(
              child: Container(
                color: Colors.black.withOpacity(
                  (1.0 - _brightness).clamp(0.0, 0.8),
                ),
              ),
            ),

            if (_showControls) ...[
              // Top Bar
              Positioned(
                top: 40,
                left: 10,
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              // Center Play/Pause Overlay
              Center(
                child: IconButton(
                  icon: Icon(
                    controller.value.isPlaying
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_filled,
                    color: Colors.white.withValues(alpha: 0.7),
                    size: 80,
                  ),
                  onPressed: () {
                    controller.value.isPlaying
                        ? videoProvider.pause()
                        : videoProvider.play();
                    _startHideTimer();
                  },
                ),
              ),

              // Bottom Controls
              Positioned(
                bottom: 30,
                left: 20,
                right: 20,
                child: GlassContainer(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VideoProgressIndicator(
                        controller,
                        allowScrubbing: true,
                        colors: VideoProgressColors(
                          playedColor: Theme.of(context).primaryColor,
                          bufferedColor: Colors.white24,
                          backgroundColor: Colors.white10,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${_formatDuration(controller.value.position)} / ${_formatDuration(controller.value.duration)}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                _volume == 0
                                    ? Icons.volume_off
                                    : Icons.volume_up,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 16),
                              IconButton(
                                icon: Icon(
                                  _isLandscape
                                      ? Icons.fullscreen_exit
                                      : Icons.fullscreen,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                onPressed: _toggleOrientation,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            // HUD Overlay
            if (_showHud)
              Positioned(
                left: _hudType == "brightness" ? 40 : null,
                right: _hudType == "volume" ? 40 : null,
                top: MediaQuery.of(context).size.height * 0.25,
                bottom: MediaQuery.of(context).size.height * 0.25,
                child:
                    Container(
                          width: 45,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(22.5),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 15),
                              Icon(
                                _hudType == "volume"
                                    ? (_hudValue == 0
                                          ? Icons.volume_off
                                          : Icons.volume_up)
                                    : (_hudValue < 0.5
                                          ? Icons.brightness_low
                                          : Icons.brightness_high),
                                color: const Color(0xffccff00),
                                size: 22,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                    horizontal: 18,
                                  ),
                                  child: Stack(
                                    alignment: Alignment.bottomCenter,
                                    children: [
                                      Container(
                                        width: 5,
                                        decoration: BoxDecoration(
                                          color: Colors.white24,
                                          borderRadius: BorderRadius.circular(
                                            2.5,
                                          ),
                                        ),
                                      ),
                                      FractionallySizedBox(
                                        heightFactor: _hudValue,
                                        child: Container(
                                          width: 5,
                                          decoration: BoxDecoration(
                                            color: const Color(0xffccff00),
                                            borderRadius: BorderRadius.circular(
                                              2.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(
                                                  0xffccff00,
                                                ).withOpacity(0.4),
                                                blurRadius: 8,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 15),
                            ],
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 200.ms)
                        .scale(
                          begin: const Offset(0.9, 0.9),
                          end: const Offset(1.0, 1.0),
                        ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }
}
