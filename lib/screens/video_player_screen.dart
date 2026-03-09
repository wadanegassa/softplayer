import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import '../providers/video_player_provider.dart';
import '../widgets/glass_container.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/theme_provider.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';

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
  bool _isLandscape = false;
  bool _showHud = false;
  String _hudType = ""; // "volume" or "brightness"
  double _hudValue = 0.0;
  Timer? _hudTimer;

  @override
  void initState() {
    super.initState();
    // _setLandscape(); // Removed to start in portrait
    _getInitialBrightness();
    _startHideTimer();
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
    _hideTimer = Timer(const Duration(seconds: 4), () {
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
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final videoProvider = context.watch<VideoPlayerProvider>();
    final playerProvider = context.watch<PlayerProvider>();
    final controller = videoProvider.controller;
    final media = videoProvider.currentMedia;

    if (controller == null || !videoProvider.isInitialized || media == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: context.watch<ThemeProvider>().primaryColor),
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
            // Ambient Background Gradient
            AnimatedContainer(
              duration: const Duration(seconds: 2),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.5,
                  colors: [
                    context.watch<ThemeProvider>().primaryColor.withValues(alpha: 0.15),
                    Colors.black,
                  ],
                ),
              ),
            ),

            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                   // Pulsing Glow around video
                  Container(
                    width: MediaQuery.of(context).size.width * 0.9,
                    height: MediaQuery.of(context).size.width * 0.9 / controller.value.aspectRatio,
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: context.watch<ThemeProvider>().primaryColor.withValues(alpha: 0.2),
                          blurRadius: 100,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true))
                   .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.05, 1.05), duration: 2000.ms),

                  AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: VideoPlayer(controller),
                    ),
                  ),
                ],
              ),
            ),
            // Software Brightness Overlay
            IgnorePointer(
              child: Container(
                color: Colors.black.withValues(alpha: 
                  (1.0 - _brightness).clamp(0.0, 0.8),
                ),
              ),
            ),

            if (_showControls) ...[
              // Top Bar
              Positioned(
                top: 40,
                left: 10,
                right: 10,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            media.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            media.artist,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        media.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: media.isFavorite ? context.watch<ThemeProvider>().primaryColor : Colors.white,
                      ),
                      onPressed: () {
                        context.read<PlaylistProvider>().toggleFavorite(media);
                      },
                    ),
                    IconButton(
                      icon: Icon(
                        _isLandscape
                            ? Icons.fullscreen_exit
                            : Icons.fullscreen,
                        color: Colors.white,
                      ),
                      onPressed: _toggleOrientation,
                    ),
                    IconButton(
                        icon: const Icon(Icons.speed, color: Colors.white),
                        onPressed: () => _showSpeedDialog(context),
                      ),
                  ],
                ),
              ),

              // Center Play/Pause Overlay
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 48),
                      onPressed: () {
                        videoProvider.skipToPrevious(playerProvider);
                        _startHideTimer();
                      },
                    ).animate().scale(delay: 100.ms),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: Icon(
                        controller.value.isPlaying
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_filled,
                        color: Colors.white.withValues(alpha: 0.9),
                        size: 80,
                      ),
                      onPressed: () {
                        controller.value.isPlaying
                            ? videoProvider.pause()
                            : videoProvider.play();
                        _startHideTimer();
                      },
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 48),
                      onPressed: () {
                        videoProvider.skipToNext(playerProvider);
                        _startHideTimer();
                      },
                    ).animate().scale(delay: 100.ms),
                  ],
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
                          playedColor: context.watch<ThemeProvider>().primaryColor,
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
                              IconButton(
                                icon: Icon(
                                  Icons.shuffle,
                                  color: videoProvider.shuffleMode
                                      ? context.watch<ThemeProvider>().primaryColor
                                      : Colors.white54,
                                  size: 20,
                                ),
                                onPressed: videoProvider.toggleShuffle,
                              ),
                              IconButton(
                                icon: Icon(
                                  _getRepeatIcon(videoProvider.repeatMode),
                                  color: videoProvider.repeatMode != VideoRepeatMode.none
                                      ? context.watch<ThemeProvider>().primaryColor
                                      : Colors.white54,
                                  size: 20,
                                ),
                                onPressed: videoProvider.toggleRepeat,
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                _volume == 0
                                    ? Icons.volume_off
                                    : Icons.volume_up,
                                color: Colors.white,
                                size: 20,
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
                            color: Colors.black.withValues(alpha: 0.5),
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
                                color: context.watch<ThemeProvider>().primaryColor,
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
                                            color: context.watch<ThemeProvider>().primaryColor,
                                            borderRadius: BorderRadius.circular(
                                              2.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: context.watch<ThemeProvider>().primaryColor.withValues(alpha: 0.4),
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

  void _showSpeedDialog(BuildContext context) {
    final videoProvider = context.read<VideoPlayerProvider>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Playback Speed',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((speed) => ChoiceChip(
                  label: Text('${speed}x'),
                  selected: videoProvider.speed == speed,
                  onSelected: (_) {
                    videoProvider.setSpeed(speed);
                    Navigator.pop(context);
                  },
                )).toList(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  IconData _getRepeatIcon(VideoRepeatMode mode) {
    switch (mode) {
      case VideoRepeatMode.one:
        return Icons.repeat_one;
      default:
        return Icons.repeat;
    }
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }
}
