import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/video_player_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/player_provider.dart';
import '../screens/video_player_screen.dart';
import 'package:simple_pip_mode/simple_pip.dart';
import 'package:simple_pip_mode/aspect_ratio.dart' as pip;

class MiniVideoPlayer extends StatefulWidget {
  const MiniVideoPlayer({super.key});

  @override
  State<MiniVideoPlayer> createState() => _MiniVideoPlayerState();
}

class _MiniVideoPlayerState extends State<MiniVideoPlayer> with WidgetsBindingObserver {
  Offset _position = const Offset(-20, -20);
  bool _initialized = false;
  bool _showMiniControls = true;
  Timer? _hideMiniControlsTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startHideTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideMiniControlsTimer?.cancel();
    super.dispose();
  }

  void _startHideTimer() {
    _hideMiniControlsTimer?.cancel();
    _hideMiniControlsTimer = Timer(const Duration(seconds: 3), () {
      final videoProvider = context.read<VideoPlayerProvider>();
      if (mounted && videoProvider.isPlaying) {
        setState(() => _showMiniControls = false);
      }
    });
  }

  void _toggleMiniControls() {
    setState(() {
      _showMiniControls = !_showMiniControls;
    });
    if (_showMiniControls) {
      _startHideTimer();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final videoProvider = context.read<VideoPlayerProvider>();
    if (state == AppLifecycleState.paused && videoProvider.isPlaying) {
      if (!videoProvider.isMiniPlayer) {
        videoProvider.toggleMiniPlayer(true);
      }
      final aspectRatio = videoProvider.controller?.value.aspectRatio ?? 1.0;
      pip.AspectRatio pipRatio = (16, 9);
      if (aspectRatio > 1.2) {
        pipRatio = (16, 9);
      } else if (aspectRatio < 0.8) {
        pipRatio = (9, 16);
      } else {
        pipRatio = (1, 1);
      }
      
      SimplePip().enterPipMode(
        aspectRatio: pipRatio,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final size = MediaQuery.of(context).size;
      final bottomPadding = MediaQuery.of(context).padding.bottom + 80; // Above NavBar
      _position = Offset(size.width - 170, size.height - 170 - bottomPadding);
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<VideoPlayerProvider, PlayerProvider>(
      builder: (context, videoProvider, playerProvider, child) {
        if (!videoProvider.isMiniPlayer || videoProvider.controller == null) {
          return const SizedBox.shrink();
        }

        final controller = videoProvider.controller!;
        // Only read primaryColor — no need to rebuild on every ThemeProvider notify
        final primaryColor = context.select<ThemeProvider, Color>((t) => t.primaryColor);

        if (!videoProvider.isPlaying) {
          _showMiniControls = true;
        }

        return Positioned(
          left: _position.dx,
          top: _position.dy,
          child: GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _position += details.delta;
                final size = MediaQuery.of(context).size;
                final bottomNavHeight = MediaQuery.of(context).padding.bottom + 65; 
                _position = Offset(
                  _position.dx.clamp(0.0, size.width - 150),
                  _position.dy.clamp(0.0, size.height - 150 - bottomNavHeight),
                );
              });
            },
            onTap: _toggleMiniControls,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
                border: Border.all(
                  color: primaryColor.withValues(alpha: 0.6),
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  children: [
                    Center(
                      child: AspectRatio(
                        aspectRatio: controller.value.aspectRatio > 0
                            ? controller.value.aspectRatio
                            : 1.0,
                        child: VideoPlayer(controller),
                      ),
                    ),
                    if (videoProvider.isBuffering)
                      const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white70,
                        ),
                      ),
                    // Controls Overlay Group
                    AnimatedOpacity(
                      opacity: _showMiniControls ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 250),
                      child: IgnorePointer(
                        ignoring: !_showMiniControls,
                        child: Stack(
                          children: [
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [Colors.black87, Colors.black26, Colors.transparent],
                                ),
                              ),
                            ),
                            // Top Right Close
                            Positioned(
                              top: 4,
                              right: 4,
                              child: IconButton(
                                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => videoProvider.stop(),
                              ),
                            ),
                            // Top Left Fullscreen
                            Positioned(
                              top: 4,
                              left: 4,
                              child: IconButton(
                                icon: const Icon(Icons.fullscreen_rounded, color: Colors.white, size: 20),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  videoProvider.toggleMiniPlayer(false);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const VideoPlayerScreen()),
                                  );
                                },
                              ),
                            ),
                            // Main Controls Row
                            Positioned(
                              bottom: 8,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 22),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      videoProvider.skipToPrevious(playerProvider);
                                    },
                                  ),
                                  _buildMiniPlayPause(videoProvider),
                                  IconButton(
                                    icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 22),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      videoProvider.skipToNext(playerProvider);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            // Progress Line
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: VideoProgressIndicator(
                                controller,
                                allowScrubbing: false,
                                colors: VideoProgressColors(
                                  playedColor: primaryColor,
                                  bufferedColor: Colors.white24,
                                  backgroundColor: Colors.transparent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
          ),
        );
      },
    );
  }

  Widget _buildMiniPlayPause(VideoPlayerProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      padding: const EdgeInsets.all(2),
      child: IconButton(
        icon: Icon(
          provider.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white,
          size: 14,
        ),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        onPressed: () {
          HapticFeedback.mediumImpact();
          provider.isPlaying ? provider.pause() : provider.play();
        },
      ),
    ).animate(target: provider.isPlaying ? 1 : 0)
     .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1), duration: 200.ms);
  }
}
