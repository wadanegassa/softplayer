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
import '../models/media_model.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen>
    with SingleTickerProviderStateMixin {
  bool _showControls = true;
  Timer? _hideTimer;
  double _volume = 1.0;
  double _brightness = 0.5;
  bool _showHud = false;
  String _hudType = ""; // "volume" or "brightness"
  double _hudValue = 0.0;
  Timer? _hudTimer;
  late AnimationController _playPauseController;

  @override
  void initState() {
    super.initState();
    _playPauseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    // Start with default orientations allowed
    SystemChrome.setPreferredOrientations([]);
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
      final controller = context.read<VideoPlayerProvider>().controller;
      if (mounted && (controller?.value.isPlaying ?? false)) {
        setState(() => _showControls = false);
      }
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
    _playPauseController.dispose();
    SystemChrome.setPreferredOrientations([]);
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
    final isCurrentlyLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    setState(() {
      if (!isCurrentlyLandscape) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final videoProvider = context.read<VideoPlayerProvider>();
    final playerProvider = context.read<PlayerProvider>();
    final theme = context.watch<ThemeProvider>();
    final controller = videoProvider.controller;

    // Select only what triggers a full screen rebuild
    final isInitialized = context.select<VideoPlayerProvider, bool>(
      (v) => v.isInitialized,
    );
    final media = context.select<VideoPlayerProvider, MediaModel?>(
      (v) => v.currentMedia,
    );

    if (controller == null || !isInitialized || media == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(
            color: context.watch<ThemeProvider>().primaryColor,
          ),
        ),
      );
    }

    if (controller.value.isPlaying) {
      _playPauseController.forward();
    } else {
      _playPauseController.reverse();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        onDoubleTapDown: videoProvider.isLocked
            ? null
            : (details) {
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
        onVerticalDragUpdate: videoProvider.isLocked
            ? null
            : (details) {
                final width = MediaQuery.of(context).size.width;
                if (details.globalPosition.dx > width / 2) {
                  // Volume control on right side
                  setState(() {
                    _volume = (_volume - details.delta.dy / 100).clamp(
                      0.0,
                      1.0,
                    );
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
                      ScreenBrightness().setApplicationScreenBrightness(
                        _brightness,
                      );
                    } catch (_) {
                      // Ignore error if not supported
                    }
                    _showHudOverlay("brightness", _brightness);
                  });
                }
              },
        child: Stack(
          children: [
            // Ambient Background Gradient (Intensified)
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    context.watch<ThemeProvider>().primaryColor.withValues(
                      alpha: 0.25,
                    ),
                    Colors.black,
                  ],
                ),
              ),
            ),

            Center(
              child: AspectRatio(
                aspectRatio: (controller.value.aspectRatio > 0)
                    ? controller.value.aspectRatio
                    : 16 / 9,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Pulsing Glow around video (Intensified & Flat) - Inherits size from AspectRatio
                    Positioned.fill(
                      child:
                          Container(
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: context
                                          .watch<ThemeProvider>()
                                          .primaryColor
                                          .withValues(alpha: 0.4),
                                      blurRadius: 120,
                                      spreadRadius: 30,
                                    ),
                                  ],
                                ),
                              )
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .scale(
                                begin: const Offset(0.98, 0.98),
                                end: const Offset(1.02, 1.02),
                                duration: 1500.ms,
                              ),
                    ),

                    // Video Player
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.zero,
                        child: Selector<VideoPlayerProvider, BoxFit>(
                          selector: (_, provider) => provider.aspectRatio,
                          builder: (context, aspectRatio, child) {
                            return FittedBox(
                              fit: aspectRatio,
                              child: SizedBox(
                                width: controller.value.size.width > 0
                                    ? controller.value.size.width
                                    : 1280,
                                height: controller.value.size.height > 0
                                    ? controller.value.size.height
                                    : 720,
                                child: VideoPlayer(controller),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Software Brightness Overlay (Higher visibility when needed)
            IgnorePointer(
              child: Container(
                color: Colors.black.withValues(
                  alpha: (1.0 - _brightness).clamp(0.0, 0.9),
                ),
              ),
            ),

            if (_showControls) ...[
              // Top Bar
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                top: _showControls && !videoProvider.isLocked ? 0 : -100,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  opacity: _showControls && !videoProvider.isLocked ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 8,
                      bottom: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: OrientationBuilder(
                      builder: (context, orientation) {
                        final isLandscape =
                            orientation == Orientation.landscape;
                        return Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isLandscape ? 40 : 10,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _buildAnimatedIconButton(
                                    icon: Icons.arrow_back_ios_new,
                                    color: Colors.white,
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          media.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: -0.5,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          "Local Video",
                                          style: TextStyle(
                                            color: Colors.white.withValues(
                                              alpha: 0.5,
                                            ),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  _buildAnimatedIconButton(
                                    icon: media.isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: media.isFavorite
                                        ? theme.primaryColor
                                        : Colors.white,
                                    onPressed: () {
                                      context
                                          .read<PlaylistProvider>()
                                          .toggleFavorite(media);
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  _buildAnimatedIconButton(
                                    icon: isLandscape
                                        ? Icons.fullscreen_exit
                                        : Icons.fullscreen,
                                    color: Colors.white,
                                    onPressed: _toggleOrientation,
                                  ),
                                  const SizedBox(width: 8),
                                  Selector<VideoPlayerProvider, bool>(
                                    selector: (_, provider) =>
                                        provider.isLocked,
                                    builder: (context, isLocked, child) {
                                      return _buildAnimatedIconButton(
                                        icon: isLocked
                                            ? Icons.lock
                                            : Icons.lock_open,
                                        color: isLocked
                                            ? theme.primaryColor
                                            : Colors.white,
                                        onPressed: () {
                                          videoProvider.toggleLock();
                                          if (!isLocked) {
                                            // Going into locked state
                                            setState(
                                                () => _showControls = false);
                                          } else {
                                            _startHideTimer();
                                          }
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  const SizedBox(
                                      width: 48), // Indent to align with title
                                  Expanded(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: [
                                          Selector<VideoPlayerProvider,
                                              VideoRepeatMode>(
                                            selector: (_, provider) =>
                                                provider.repeatMode,
                                            builder:
                                                (context, repeatMode, child) {
                                              return _buildAnimatedIconButton(
                                                icon: _getRepeatIcon(
                                                  repeatMode,
                                                ),
                                                size: 20,
                                                color: repeatMode !=
                                                        VideoRepeatMode.none
                                                    ? theme.primaryColor
                                                    : Colors.white70,
                                                onPressed:
                                                    videoProvider.toggleRepeat,
                                              );
                                            },
                                          ),
                                          Selector<VideoPlayerProvider, bool>(
                                            selector: (_, provider) =>
                                                provider.shuffleMode,
                                            builder:
                                                (context, shuffleMode, child) {
                                              return _buildAnimatedIconButton(
                                                icon: Icons.shuffle,
                                                size: 20,
                                                color: shuffleMode
                                                    ? theme.primaryColor
                                                    : Colors.white70,
                                                onPressed:
                                                    videoProvider.toggleShuffle,
                                              );
                                            },
                                          ),
                                          Selector<VideoPlayerProvider, double>(
                                            selector: (_, provider) =>
                                                provider.speed,
                                            builder: (context, speed, child) {
                                              return PopupMenuButton<double>(
                                                initialValue: speed,
                                                onSelected: (s) =>
                                                    videoProvider.setSpeed(s),
                                                itemBuilder: (context) => [
                                                  0.5,
                                                  0.75,
                                                  1.0,
                                                  1.25,
                                                  1.5,
                                                  2.0,
                                                ]
                                                    .map(
                                                      (s) => PopupMenuItem(
                                                        value: s,
                                                        child: Text(
                                                          "${s}x",
                                                          style:
                                                              const TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                    )
                                                    .toList(),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Icons.speed,
                                                        size: 20,
                                                        color: speed != 1.0
                                                            ? theme.primaryColor
                                                            : Colors.white70,
                                                      ),
                                                      if (speed != 1.0) ...[
                                                        const SizedBox(
                                                          width: 4,
                                                        ),
                                                        Text(
                                                          "${speed}x",
                                                          style: TextStyle(
                                                            color:
                                                                theme.primaryColor,
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                          Selector<VideoPlayerProvider, int?>(
                                            selector: (_, provider) =>
                                                provider.sleepTimerMinutes,
                                            builder: (context,
                                                sleepTimerMinutes, child) {
                                              return _buildAnimatedIconButton(
                                                icon: Icons.timer_outlined,
                                                size: 20,
                                                color: sleepTimerMinutes != null
                                                    ? theme.primaryColor
                                                    : Colors.white70,
                                                onPressed: () =>
                                                    _showSleepTimerDialog(
                                                  context,
                                                ),
                                              );
                                            },
                                          ),
                                          _buildAnimatedIconButton(
                                            icon: Icons.aspect_ratio_rounded,
                                            size: 20,
                                            color: Colors.white70,
                                            onPressed: () {
                                              final modes = [
                                                BoxFit.contain,
                                                BoxFit.cover,
                                                BoxFit.fill,
                                              ];
                                              final next = modes[(modes.indexOf(
                                                            videoProvider
                                                                .aspectRatio,
                                                          ) +
                                                          1) %
                                                      modes.length];
                                              videoProvider.setAspectRatio(
                                                next,
                                              );
                                              _startHideTimer();
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              if (videoProvider.isLocked)
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Center(
                    child:
                        IconButton(
                              icon: const Icon(
                                Icons.lock_open,
                                color: Colors.white,
                                size: 30,
                              ),
                              onPressed: videoProvider.toggleLock,
                            )
                            .animate(onPlay: (c) => c.repeat())
                            .shimmer(duration: 2000.ms),
                  ),
                ),

              // Center Controls (Main Play/Pause)
              Positioned(
                top: 80, // below top bar
                bottom: 170, // above bottom bar (progress + buttons)
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  opacity: _showControls && !videoProvider.isLocked ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isLandscape =
                          constraints.maxWidth > constraints.maxHeight;
                      final screenHeight = constraints.maxHeight;
                      final screenWidth = constraints.maxWidth;

                      // Dynamic scaling based on screen size
                      final scaleFactor = isLandscape
                          ? (screenHeight / 300).clamp(0.6, 1.1)
                          : (screenWidth / 400).clamp(0.7, 1.0);

                      final iconSize =
                          (isLandscape ? 52.0 : 48.0) * scaleFactor;
                      final playIconSize =
                          (isLandscape ? 90.0 : 80.0) * scaleFactor;
                      final spacing = (isLandscape ? 48.0 : 36.0) * scaleFactor;

                      return Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildAnimatedIconButton(
                              icon: Icons.skip_previous_rounded,
                              size: iconSize,
                              onPressed: () {
                                if (!_showControls) return;
                                videoProvider.skipToPrevious(playerProvider);
                                _startHideTimer();
                              },
                            ),
                            SizedBox(width: spacing),
                            _buildAnimatedIconButton(
                              isAnimatedIcon: true,
                              animatedIcon: AnimatedIcons.play_pause,
                              progress: _playPauseController,
                              size: playIconSize,
                              onPressed: () {
                                if (!_showControls) {
                                  _toggleControls();
                                  return;
                                }
                                if (controller.value.isPlaying) {
                                  videoProvider.pause();
                                  _playPauseController.reverse();
                                } else {
                                  videoProvider.play();
                                  _playPauseController.forward();
                                }
                                _startHideTimer();
                              },
                            ),
                            SizedBox(width: spacing),
                            _buildAnimatedIconButton(
                              icon: Icons.skip_next_rounded,
                              size: iconSize,
                              onPressed: () {
                                if (!_showControls) return;
                                videoProvider.skipToNext(playerProvider);
                                _startHideTimer();
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Bottom Progress & Secondary Controls
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                bottom: _showControls && !videoProvider.isLocked ? 0 : -250,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.9),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 1.0],
                    ),
                  ),
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom + 8,
                    top: 24,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isLandscape =
                          constraints.maxWidth > constraints.maxHeight;
                      final sidePadding = isLandscape
                          ? (constraints.maxWidth * 0.1).clamp(40.0, 100.0)
                          : 20.0;

                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: sidePadding),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RepaintBoundary(
                              child: VideoProgressIndicator(
                                controller,
                                allowScrubbing: true,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                colors: VideoProgressColors(
                                  playedColor: context
                                      .watch<ThemeProvider>()
                                      .primaryColor,
                                  bufferedColor: Colors.white24,
                                  backgroundColor: Colors.white10,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  ValueListenableBuilder(
                                    valueListenable: controller,
                                    builder:
                                        (
                                          context,
                                          VideoPlayerValue value,
                                          child,
                                        ) {
                                          return Text(
                                            _formatDuration(value.position),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'monospace',
                                            ),
                                          );
                                        },
                                  ),
                                  ValueListenableBuilder(
                                    valueListenable: controller,
                                    builder:
                                        (
                                          context,
                                          VideoPlayerValue value,
                                          child,
                                        ) {
                                          return Text(
                                            _formatDuration(value.duration),
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.6,
                                              ),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: 'monospace',
                                            ),
                                          );
                                        },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
            // Sleek Pill HUD Overlay
            if (_showHud)
              Positioned(
                left: _hudType == "brightness" ? 20 : null,
                right: _hudType == "volume" ? 20 : null,
                top: MediaQuery.of(context).size.height * 0.3,
                bottom: MediaQuery.of(context).size.height * 0.3,
                child:
                    Container(
                          width: 50,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(
                              25,
                            ), // Pill shape
                            border: Border.all(
                              color: context
                                  .watch<ThemeProvider>()
                                  .primaryColor
                                  .withValues(alpha: 0.4),
                              width: 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: context
                                    .watch<ThemeProvider>()
                                    .primaryColor
                                    .withValues(alpha: 0.15),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 15),
                                child: Icon(
                                  _hudType == "volume"
                                      ? (_hudValue == 0
                                            ? Icons.volume_off
                                            : Icons.volume_up)
                                      : (_hudValue < 0.5
                                            ? Icons.brightness_low
                                            : Icons.brightness_high),
                                  color: context
                                      .watch<ThemeProvider>()
                                      .primaryColor,
                                  size: 20,
                                ).animate().scale(duration: 200.ms),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 15,
                                    horizontal: 21,
                                  ),
                                  child: Stack(
                                    alignment: Alignment.bottomCenter,
                                    children: [
                                      Container(
                                        width: 4,
                                        decoration: BoxDecoration(
                                          color: Colors.white12,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                      FractionallySizedBox(
                                        heightFactor: _hudValue,
                                        child: Container(
                                          width: 4,
                                          decoration: BoxDecoration(
                                            color: context
                                                .watch<ThemeProvider>()
                                                .primaryColor,
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: context
                                                    .watch<ThemeProvider>()
                                                    .primaryColor
                                                    .withValues(alpha: 0.6),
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
                              Padding(
                                padding: const EdgeInsets.only(bottom: 15),
                                child: Text(
                                  "${(_hudValue * 100).toInt()}%",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 200.ms)
                        .slideX(
                          begin: _hudType == "brightness" ? -0.5 : 0.5,
                          end: 0,
                          duration: 200.ms,
                          curve: Curves.easeOutCubic,
                        ),
              ),
          ],
        ),
      ),
    );
  }

  void _showSleepTimerDialog(BuildContext context) {
    final videoProvider = context.read<VideoPlayerProvider>();
    final theme = context.read<ThemeProvider>();

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Sleep Timer",
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Material(
              color: Colors.transparent,
              child: GlassContainer(
                borderRadius: 28,
                opacity: 0.1,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Icon(
                      Icons.timer_outlined,
                      color: theme.primaryColor,
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Sleep Timer',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Stop playback automatically',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [null, 5, 15, 30, 60].map((mins) {
                        final isSelected =
                            videoProvider.sleepTimerMinutes == mins;
                        return InkWell(
                          onTap: () {
                            videoProvider.setSleepTimer(mins);
                            Navigator.pop(context);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.primaryColor
                                  : Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? theme.primaryColor
                                    : Colors.white12,
                                width: 1.5,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: theme.primaryColor.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Text(
                              mins == null ? 'Off' : '${mins}m',
                              style: TextStyle(
                                color: isSelected ? Colors.black : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.0).animate(
              CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic),
            ),
            child: child,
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


  Widget _buildAnimatedIconButton({
    IconData? icon,
    AnimatedIconData? animatedIcon,
    Animation<double>? progress,
    bool isAnimatedIcon = false,
    Color color = Colors.white,
    double size = 24,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: isAnimatedIcon
          ? AnimatedIcon(
              icon: animatedIcon!,
              progress: progress!,
              color: color,
              size: size,
            )
          : Icon(icon, color: color, size: size),
      onPressed: () {
        Feedback.forTap(context);
        onPressed();
      },
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }
}
