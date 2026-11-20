import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/video_player_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/player_provider.dart';
import '../screens/video_player_screen.dart';

class MiniVideoPlayer extends StatefulWidget {
  const MiniVideoPlayer({super.key});

  @override
  State<MiniVideoPlayer> createState() => _MiniVideoPlayerState();
}

class _MiniVideoPlayerState extends State<MiniVideoPlayer> {
  Offset? _position;
  bool _showMiniControls = true;
  Timer? _hideMiniControlsTimer;

  @override
  void dispose() {
    _hideMiniControlsTimer?.cancel();
    super.dispose();
  }

  void _startHideTimer() {
    _hideMiniControlsTimer?.cancel();
    _hideMiniControlsTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      final videoProvider = context.read<VideoPlayerProvider>();
      if (videoProvider.isPlaying) {
        setState(() => _showMiniControls = false);
      }
    });
  }

  void _toggleMiniControls() {
    setState(() => _showMiniControls = !_showMiniControls);
    if (_showMiniControls) _startHideTimer();
  }

  Offset _defaultPosition(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomPadding = MediaQuery.of(context).padding.bottom + 80;
    return Offset(size.width - 170, size.height - 170 - bottomPadding);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<VideoPlayerProvider, PlayerProvider>(
      builder: (context, videoProvider, playerProvider, child) {
        // Hide while in system PiP — PipWidget owns the surface then.
        if (!videoProvider.isMiniPlayer ||
            videoProvider.isInSystemPip ||
            videoProvider.videoController == null) {
          return const SizedBox.shrink();
        }

        final videoController = videoProvider.videoController!;
        final primaryColor =
            context.select<ThemeProvider, Color>((t) => t.primaryColor);
        final pos = _position ?? _defaultPosition(context);
        final showControls =
            _showMiniControls || !videoProvider.isPlaying;

        return Positioned(
          left: pos.dx,
          top: pos.dy,
          child: GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                final size = MediaQuery.of(context).size;
                final bottomNavHeight =
                    MediaQuery.of(context).padding.bottom + 65;
                final next = (_position ?? pos) + details.delta;
                _position = Offset(
                  next.dx.clamp(0.0, size.width - 150),
                  next.dy.clamp(0.0, size.height - 150 - bottomNavHeight),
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
                        aspectRatio: videoProvider.videoAspectRatio > 0
                            ? videoProvider.videoAspectRatio
                            : 1.0,
                        child: Video(
                          controller: videoController,
                          controls: null,
                        ),
                      ),
                    ),
                    if (videoProvider.isBuffering)
                      const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white70,
                        ),
                      ),
                    AnimatedOpacity(
                      opacity: showControls ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 250),
                      child: IgnorePointer(
                        ignoring: !showControls,
                        child: Stack(
                          children: [
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Colors.black87,
                                    Colors.black26,
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => videoProvider.stop(),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              left: 4,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.fullscreen_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  videoProvider.toggleMiniPlayer(false);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const VideoPlayerScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.skip_previous_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      videoProvider
                                          .skipToPrevious(playerProvider);
                                    },
                                  ),
                                  _buildMiniPlayPause(videoProvider),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.skip_next_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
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
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: _buildMiniProgress(
                                videoProvider,
                                primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().scale(
                  duration: 400.ms,
                  curve: Curves.easeOutBack,
                ),
          ),
        );
      },
    );
  }

  Widget _buildMiniProgress(VideoPlayerProvider provider, Color color) {
    final duration = provider.duration;
    final position = provider.position;
    final double ratio = duration > Duration.zero
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;

    return SizedBox(
      height: 3,
      child: FractionallySizedBox(
        widthFactor: ratio.clamp(0.0, 1.0),
        child: Container(decoration: BoxDecoration(color: color)),
      ),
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
          provider.isPlaying
              ? Icons.pause_rounded
              : Icons.play_arrow_rounded,
          color: Colors.white,
          size: 14,
        ),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        onPressed: () {
          HapticFeedback.mediumImpact();
          if (provider.isPlaying) {
            provider.pause();
          } else {
            provider.play();
          }
          _startHideTimer();
        },
      ),
    )
        .animate(target: provider.isPlaying ? 1 : 0)
        .scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1.1, 1.1),
          duration: 200.ms,
        );
  }
}
