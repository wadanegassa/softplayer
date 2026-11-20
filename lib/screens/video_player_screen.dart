import 'dart:io';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:provider/provider.dart';
import '../providers/video_player_provider.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../models/media_model.dart';
import '../widgets/sleep_timer_sheet.dart';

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
  String _hudType = "";
  double _hudValue = 0.0;
  Timer? _hudTimer;
  bool _showLeftIndicator = false;
  bool _showRightIndicator = false;
  Timer? _leftIndicatorTimer;
  Timer? _rightIndicatorTimer;
  bool _isDragging = false;
  Duration _scrubPreviewTime = Duration.zero;
  Uint8List? _scrubThumb;
  Timer? _scrubThumbTimer;
  late AnimationController _playPauseController;

  @override
  void initState() {
    super.initState();
    _playPauseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    SystemChrome.setPreferredOrientations([]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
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
      if (_isDragging) return;
      final videoProvider = context.read<VideoPlayerProvider>();
      if (mounted && videoProvider.isPlaying) {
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
    _leftIndicatorTimer?.cancel();
    _rightIndicatorTimer?.cancel();
    _scrubThumbTimer?.cancel();
    _playPauseController.dispose();
    SystemChrome.setPreferredOrientations([]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _triggerDoubleTapIndicator(bool isLeft) {
    if (isLeft) {
      _leftIndicatorTimer?.cancel();
      setState(() => _showLeftIndicator = true);
      _leftIndicatorTimer = Timer(const Duration(milliseconds: 650), () {
        if (mounted) setState(() => _showLeftIndicator = false);
      });
    } else {
      _rightIndicatorTimer?.cancel();
      setState(() => _showRightIndicator = true);
      _rightIndicatorTimer = Timer(const Duration(milliseconds: 650), () {
        if (mounted) setState(() => _showRightIndicator = false);
      });
    }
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
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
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
    final accent = Theme.of(context).colorScheme.primary;

    final isInitialized = context.select<VideoPlayerProvider, bool>(
      (v) => v.isInitialized,
    );
    final media = context.select<VideoPlayerProvider, MediaModel?>(
      (v) => v.currentMedia,
    );
    final videoController = videoProvider.videoController;

    if (videoController == null || !isInitialized || media == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(
            color: accent,
          ),
        ),
      );
    }

    final isPlaying = context.select<VideoPlayerProvider, bool>(
      (v) => v.isPlaying,
    );
    if (isPlaying) {
      _playPauseController.forward();
    } else {
      _playPauseController.reverse();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.read<VideoPlayerProvider>().toggleMiniPlayer(true);
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GestureDetector(
        onTap: _toggleControls,
        onDoubleTap: () {},
        onDoubleTapDown: (details) {
          if (videoProvider.isLocked) return;
          final width = MediaQuery.of(context).size.width;
          final currentPos = videoProvider.position;
          final duration = videoProvider.duration;
          if (details.globalPosition.dx < width / 2) {
            HapticFeedback.lightImpact();
            final target = currentPos - const Duration(seconds: 10);
            videoProvider.seekTo(target < Duration.zero ? Duration.zero : target);
            _triggerDoubleTapIndicator(true);
          } else {
            HapticFeedback.lightImpact();
            final target = currentPos + const Duration(seconds: 10);
            videoProvider.seekTo(target > duration ? duration : target);
            _triggerDoubleTapIndicator(false);
          }
          setState(() => _showControls = true);
          _startHideTimer();
        },
        onVerticalDragUpdate: videoProvider.isLocked
            ? null
            : (details) {
                final width = MediaQuery.of(context).size.width;
                if (details.globalPosition.dx > width / 2) {
                  setState(() {
                    _volume = (_volume - details.delta.dy / 100).clamp(0.0, 1.0);
                    videoProvider.setVolume(_volume);
                    _showHudOverlay("volume", _volume);
                  });
                } else {
                  setState(() {
                    _brightness = (_brightness - details.delta.dy / 100).clamp(0.0, 1.0);
                    try {
                      ScreenBrightness().setApplicationScreenBrightness(_brightness);
                    } catch (_) {}
                    _showHudOverlay("brightness", _brightness);
                  });
                }
              },
        child: Stack(
          children: [
            Container(color: Colors.black),

            Center(
              child: AspectRatio(
                aspectRatio: (videoProvider.videoAspectRatio > 0)
                    ? videoProvider.videoAspectRatio
                    : 16 / 9,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Container(color: Colors.black),
                    ),
                    Positioned.fill(
                      child: Selector<VideoPlayerProvider, BoxFit>(
                        selector: (_, provider) => provider.aspectRatio,
                        builder: (context, aspectRatio, child) {
                          return FittedBox(
                            fit: aspectRatio,
                            child: SizedBox(
                              width: videoProvider.videoSize.width > 0 ? videoProvider.videoSize.width : 1920,
                              height: videoProvider.videoSize.height > 0 ? videoProvider.videoSize.height : 1080,
                              child: Video(controller: videoController, controls: null),
                            ),
                          );
                        },
                      ),
                    ),
                    // On-screen subtitles
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 28,
                      child: Selector<VideoPlayerProvider, List<String>>(
                        selector: (_, p) => p.subtitleText,
                        builder: (context, lines, _) {
                          if (lines.isEmpty) return const SizedBox.shrink();
                          return IgnorePointer(
                            child: AnimatedOpacity(
                              opacity: _showControls ? 0.35 : 1,
                              duration: const Duration(milliseconds: 200),
                              child: Column(
                                children: lines
                                    .where((l) => l.trim().isNotEmpty)
                                    .map(
                                      (line) => Container(
                                        margin: const EdgeInsets.only(bottom: 4),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.55),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          line,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            height: 1.25,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            IgnorePointer(
              child: Container(
                color: Colors.black.withValues(alpha: (1.0 - _brightness).clamp(0.0, 0.85)),
              ),
            ),

            if (_showLeftIndicator)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: MediaQuery.of(context).size.width / 2,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.12),
                          Colors.transparent,
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Center(
                      child: ClipOval(
                        child: Container(
                          color: Colors.black38,
                          padding: const EdgeInsets.all(20),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.fast_rewind, color: Colors.white, size: 36),
                              SizedBox(height: 4),
                              Text("-10s", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ).animate().fadeIn(duration: 150.ms).fadeOut(delay: 350.ms, duration: 150.ms),
              ),

            if (_showRightIndicator)
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: MediaQuery.of(context).size.width / 2,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: 0.12),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Center(
                      child: ClipOval(
                        child: Container(
                          color: Colors.black38,
                          padding: const EdgeInsets.all(20),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.fast_forward, color: Colors.white, size: 36),
                              SizedBox(height: 4),
                              Text("+10s", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ).animate().fadeIn(duration: 150.ms).fadeOut(delay: 350.ms, duration: 150.ms),
              ),

            if (_showControls) ...[
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  opacity: _showControls && !videoProvider.isLocked ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, bottom: 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          IgnorePointer(
                            ignoring: videoProvider.isLocked,
                            child: _buildIconButton(icon: Icons.arrow_back_ios_new, onPressed: () {
                              context.read<VideoPlayerProvider>().toggleMiniPlayer(true);
                              Navigator.pop(context);
                            }),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: IgnorePointer(
                              ignoring: videoProvider.isLocked,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(media.title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text("Local Video", style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11)),
                                ],
                              ),
                            ),
                          ),
                          IgnorePointer(
                            ignoring: videoProvider.isLocked,
                            child: _buildIconButton(
                              icon: media.isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: media.isFavorite ? accent : Colors.white,
                              onPressed: () => context.read<PlaylistProvider>().toggleFavorite(media),
                            ),
                          ),
                          IgnorePointer(
                            ignoring: videoProvider.isLocked,
                            child: _buildIconButton(icon: Icons.fullscreen, onPressed: _toggleOrientation),
                          ),
                          // Lock button always tappable
                          _buildIconButton(
                            icon: videoProvider.isLocked ? Icons.lock : Icons.lock_open,
                            color: videoProvider.isLocked ? accent : Colors.white,
                            onPressed: () {
                              videoProvider.toggleLock();
                              setState(() {
                                _showControls = !videoProvider.isLocked;
                              });
                              if (!videoProvider.isLocked) _startHideTimer();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              Center(
                child: IgnorePointer(
                  ignoring: videoProvider.isLocked,
                  child: AnimatedOpacity(
                    opacity: _showControls && !videoProvider.isLocked ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildMainControl(
                          icon: Icons.skip_previous_rounded,
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            videoProvider.skipToPrevious(playerProvider);
                          },
                        ),
                        const SizedBox(width: 40),
                        _buildPlayPause(onPressed: () {
                          if (videoProvider.isPlaying) {
                            videoProvider.pause();
                          } else {
                            videoProvider.play();
                          }
                          _startHideTimer();
                        }),
                        const SizedBox(width: 40),
                        _buildMainControl(
                          icon: Icons.skip_next_rounded,
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            videoProvider.skipToNext(playerProvider);
                          },
                        ),
                      ],
                    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                  ),
                ),
              ),

              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  ignoring: videoProvider.isLocked,
                  child: AnimatedOpacity(
                    opacity: _showControls && !videoProvider.isLocked ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        bottom: MediaQuery.of(context).padding.bottom + 16,
                        top: 24,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Selector<VideoPlayerProvider, Duration>(
                                selector: (_, p) => p.position,
                                builder: (context, position, _) => Text(
                                  _formatDuration(position),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: _buildVideoProgress(videoProvider, accent),
                              ),
                              Selector<VideoPlayerProvider, Duration>(
                                selector: (_, p) => p.duration,
                                builder: (context, duration, _) => Text(
                                  _formatDuration(duration),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return FittedBox(
                                fit: BoxFit.scaleDown,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minWidth: constraints.maxWidth,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Selector<VideoPlayerProvider, bool>(
                                        selector: (_, p) => p.shuffleMode,
                                        builder: (context, shuffleMode, _) =>
                                            _buildFeatureIcon(
                                          icon: Icons.shuffle_rounded,
                                          isActive: shuffleMode,
                                          onPressed:
                                              videoProvider.toggleShuffle,
                                        ),
                                      ),
                                      Selector<VideoPlayerProvider,
                                          VideoRepeatMode>(
                                        selector: (_, p) => p.repeatMode,
                                        builder: (context, repeatMode, _) =>
                                            _buildFeatureIcon(
                                          icon: repeatMode ==
                                                  VideoRepeatMode.one
                                              ? Icons.repeat_one_rounded
                                              : Icons.repeat_rounded,
                                          isActive: repeatMode !=
                                              VideoRepeatMode.none,
                                          onPressed:
                                              videoProvider.toggleRepeat,
                                          badge: repeatMode ==
                                                  VideoRepeatMode.one
                                              ? '1'
                                              : null,
                                        ),
                                      ),
                                      Selector<VideoPlayerProvider, double>(
                                        selector: (_, p) => p.speed,
                                        builder: (context, speed, _) =>
                                            _buildFeatureIcon(
                                          icon: Icons.speed,
                                          isActive: speed != 1.0,
                                          onPressed: () =>
                                              _showSpeedDialog(context),
                                          badge: speed != 1.0
                                              ? '${speed}x'
                                              : null,
                                        ),
                                      ),
                                      Selector<VideoPlayerProvider, int?>(
                                        selector: (_, p) =>
                                            p.sleepTimerMinutes,
                                        builder:
                                            (context, sleepTimerMinutes, _) =>
                                                _buildFeatureIcon(
                                          icon: Icons.timer_outlined,
                                          isActive:
                                              sleepTimerMinutes != null,
                                          onPressed: () =>
                                              _showSleepTimerDialog(
                                                  context),
                                        ),
                                      ),
                                      Selector<VideoPlayerProvider, BoxFit>(
                                        selector: (_, p) => p.aspectRatio,
                                        builder: (context, fit, _) =>
                                            _buildFeatureIcon(
                                          icon: Icons.aspect_ratio_rounded,
                                          isActive: fit != BoxFit.contain,
                                          onPressed: () =>
                                              _showAspectRatioSheet(
                                                  context),
                                        ),
                                      ),
                                      _buildFeatureIcon(
                                        icon: Icons.closed_caption_rounded,
                                        isActive: false,
                                        onPressed: () =>
                                            _showSubtitleSheet(context),
                                      ),
                                      _buildFeatureIcon(
                                        icon: Icons
                                            .picture_in_picture_alt_rounded,
                                        isActive: false,
                                        onPressed: () async {
                                          HapticFeedback.mediumImpact();
                                          final entered =
                                              await videoProvider
                                                  .enterSystemPip(
                                                      force: true);
                                          if (!context.mounted) return;
                                          videoProvider
                                              .toggleMiniPlayer(true);
                                          Navigator.pop(context);
                                          if (!entered &&
                                              context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Picture-in-Picture unavailable on this device',
                                                ),
                                                duration:
                                                    Duration(seconds: 2),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],

            if (videoProvider.isLocked)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      _showControls = !_showControls;
                    });
                    if (_showControls) {
                      _startHideTimer();
                    }
                  },
                  child: Stack(
                    children: [
                      if (_showControls)
                        Center(
                          child: AnimatedOpacity(
                            opacity: _showControls ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 300),
                            child: Center(
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: Center(
                                  child: IconButton(
                                    icon: const Icon(Icons.lock_open, color: Colors.white, size: 36),
                                    onPressed: () {
                                      HapticFeedback.mediumImpact();
                                      videoProvider.toggleLock();
                                      setState(() {
                                        _showControls = true;
                                      });
                                      _startHideTimer();
                                    },
                                  ),
                                ),
                              ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2000.ms),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

            if (_showHud) _buildHudOverlay(accent),
          ],
        ),
      ),
    ),
  );
}

void _updateScrubPreview(VideoPlayerProvider provider, Duration seekDuration) {
    _scrubPreviewTime = seekDuration;
    _scrubThumbTimer?.cancel();
    final media = provider.currentMedia;
    if (media == null) return;
    _scrubThumbTimer = Timer(const Duration(milliseconds: 120), () async {
      try {
        final bytes = await VideoThumbnail.thumbnailData(
          video: media.path,
          imageFormat: ImageFormat.JPEG,
          timeMs: seekDuration.inMilliseconds,
          maxWidth: 220,
          quality: 60,
        );
        if (mounted && _isDragging) {
          setState(() => _scrubThumb = bytes);
        }
      } catch (_) {}
    });
  }

  Widget _buildVideoProgress(VideoPlayerProvider provider, Color accent) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final duration = provider.duration;
        final position = provider.position;
        final double ratio =
            duration > Duration.zero ? position.inMilliseconds / duration.inMilliseconds : 0.0;

        void seekFromDx(double dx) {
          final dragRatio = (dx / constraints.maxWidth).clamp(0.0, 1.0);
          final seekDuration = Duration(
            milliseconds: (duration.inMilliseconds * dragRatio)
                .round()
                .clamp(0, duration.inMilliseconds),
          );
          provider.seekTo(seekDuration);
          _updateScrubPreview(provider, seekDuration);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            seekFromDx(details.localPosition.dx);
            setState(() => _showControls = true);
            _startHideTimer();
          },
          onHorizontalDragStart: (details) {
            _isDragging = true;
            seekFromDx(details.localPosition.dx);
            setState(() => _showControls = true);
          },
          onHorizontalDragUpdate: (details) {
            seekFromDx(details.localPosition.dx);
            setState(() {});
          },
          onHorizontalDragEnd: (details) {
            _isDragging = false;
            _scrubThumb = null;
            setState(() {});
            _startHideTimer();
          },
          onHorizontalDragCancel: () {
            _isDragging = false;
            _scrubThumb = null;
            setState(() {});
            _startHideTimer();
          },
          onVerticalDragStart: (details) {
            _isDragging = true;
            seekFromDx(details.localPosition.dx);
            setState(() => _showControls = true);
          },
          onVerticalDragUpdate: (details) {
            seekFromDx(details.localPosition.dx);
            setState(() {});
          },
          onVerticalDragEnd: (details) {
            _isDragging = false;
            _scrubThumb = null;
            setState(() {});
            _startHideTimer();
          },
          onVerticalDragCancel: () {
            _isDragging = false;
            _scrubThumb = null;
            setState(() {});
            _startHideTimer();
          },
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              if (_isDragging)
                Positioned(
                  left: (ratio * constraints.maxWidth - 60).clamp(0.0, constraints.maxWidth - 120),
                  bottom: 44,
                  child: Column(
                    children: [
                      if (_scrubThumb != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            _scrubThumb!,
                            width: 120,
                            height: 68,
                            fit: BoxFit.cover,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _formatDuration(_scrubPreviewTime),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
            height: 40,
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: ratio.clamp(0.0, 1.0),
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  left: (ratio.clamp(0.0, 1.0) * constraints.maxWidth) - 6,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIconButton({required IconData icon, required VoidCallback onPressed, Color color = Colors.white}) {
    return IconButton(
      icon: Icon(icon, color: color, size: 22),
      onPressed: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      style: IconButton.styleFrom(
        backgroundColor: Colors.black26,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildFeatureIcon({required IconData icon, required bool isActive, required VoidCallback onPressed, String? badge}) {
    final primary = Theme.of(context).colorScheme.primary;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topRight,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          icon: Icon(icon, color: isActive ? primary : Colors.white70, size: 22),
          onPressed: () {
            HapticFeedback.selectionClick();
            onPressed();
          },
          tooltip: badge,
        ).animate(target: isActive ? 1 : 0).scale(
              duration: 200.ms,
              begin: const Offset(1, 1),
              end: const Offset(1.15, 1.15),
            ),
        if (badge != null)
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ).animate().fadeIn().scale(),
      ],
    );
  }

  Widget _buildMainControl({required IconData icon, required VoidCallback onPressed}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white10),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 26),
        onPressed: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
        padding: const EdgeInsets.all(8),
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true))
     .shimmer(duration: 3000.ms, color: Colors.white10);
  }

  Widget _buildPlayPause({required VoidCallback onPressed}) {
    final primary = Theme.of(context).colorScheme.primary;
    final isPlaying = context.select<VideoPlayerProvider, bool>((v) => v.isPlaying);

    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: primary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: primary.withValues(alpha: 0.6), blurRadius: 30, spreadRadius: 4),
        ],
      ),
      child: IconButton(
        icon: AnimatedIcon(
          icon: AnimatedIcons.play_pause,
          progress: _playPauseController,
          color: Colors.black,
          size: 44,
        ),
        onPressed: () {
          HapticFeedback.mediumImpact();
          onPressed();
        },
      ),
    ).animate(target: isPlaying ? 1 : 0)
     .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1), duration: 400.ms, curve: Curves.elasticOut);
  }

  Widget _buildHudOverlay(Color accent) {
    return Positioned(
      left: _hudType == "brightness" ? 32 : null,
      right: _hudType == "volume" ? 32 : null,
      top: 0,
      bottom: 0,
      child: Center(
        child: Container(
          width: 40,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(_hudType == "volume" ? (_hudValue == 0 ? Icons.volume_off : Icons.volume_up) : Icons.brightness_6, color: accent, size: 20),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(width: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(2))),
                      FractionallySizedBox(heightFactor: _hudValue, child: Container(width: 4, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2)))),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text("${(_hudValue * 100).toInt()}", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 200.ms);
  }

  void _showAspectRatioSheet(BuildContext context) {
    final videoProvider = context.read<VideoPlayerProvider>();
    final options = <(String, BoxFit)>[
      ('Fit', BoxFit.contain),
      ('Fill', BoxFit.cover),
      ('Stretch', BoxFit.fill),
      ('Width', BoxFit.fitWidth),
      ('Height', BoxFit.fitHeight),
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(title: Text('Aspect Ratio', style: TextStyle(fontWeight: FontWeight.bold))),
              ...options.map((o) {
                final selected = videoProvider.aspectRatio == o.$2;
                return ListTile(
                  title: Text(o.$1),
                  trailing: selected ? Icon(Icons.check, color: Theme.of(ctx).colorScheme.primary) : null,
                  onTap: () {
                    videoProvider.setAspectRatio(o.$2);
                    Navigator.pop(ctx);
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _showSubtitleSheet(BuildContext context) {
    final videoProvider = context.read<VideoPlayerProvider>();
    final media = videoProvider.currentMedia;
    final sidecar = <File>[];
    if (media != null) {
      final dir = File(media.path).parent;
      if (dir.existsSync()) {
        sidecar.addAll(
          dir
              .listSync()
              .whereType<File>()
              .where((f) {
                final lower = f.path.toLowerCase();
                return lower.endsWith('.srt') ||
                    lower.endsWith('.vtt') ||
                    lower.endsWith('.ass');
              }),
        );
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text('Subtitles', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: const Icon(Icons.subtitles_off_rounded),
                title: const Text('Off'),
                onTap: () {
                  videoProvider.disableSubtitles();
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.subtitles_rounded),
                title: const Text('Auto / Embedded'),
                onTap: () {
                  videoProvider.setSubtitleTrack(SubtitleTrack.auto());
                  Navigator.pop(ctx);
                },
              ),
              ...videoProvider.subtitleTracks.map((track) {
                final label = [
                  if (track.title != null && track.title!.isNotEmpty) track.title!,
                  if (track.language != null && track.language!.isNotEmpty) track.language!,
                  track.id,
                ].join(' · ');
                return ListTile(
                  leading: const Icon(Icons.closed_caption),
                  title: Text(label),
                  onTap: () {
                    videoProvider.setSubtitleTrack(track);
                    Navigator.pop(ctx);
                  },
                );
              }),
              ...sidecar.map((file) {
                final name = file.path.split(Platform.pathSeparator).last;
                return ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(name),
                  subtitle: const Text('External file'),
                  onTap: () {
                    videoProvider.loadExternalSubtitle(file.path);
                    Navigator.pop(ctx);
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _showSpeedDialog(BuildContext context) {
    final videoProvider = context.read<VideoPlayerProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.speed_rounded, color: colorScheme.primary, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    'Playback Speed',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((speed) {
                    final isSelected = videoProvider.speed == speed;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: Text('${speed}x'),
                        selected: isSelected,
                        selectedColor: colorScheme.primary.withValues(alpha: 0.2),
                        backgroundColor: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
                        side: BorderSide(
                          color: isSelected
                              ? colorScheme.primary
                              : (isDark ? Colors.white.withValues(alpha: 0.05) : colorScheme.primary.withValues(alpha: 0.08)),
                        ),
                        labelStyle: TextStyle(
                          color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (_) {
                          videoProvider.setSpeed(speed);
                          Navigator.pop(context);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showSleepTimerDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const SleepTimerSheet(isVideo: true),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String h = d.inHours > 0 ? "${d.inHours}:" : "";
    String m = twoDigits(d.inMinutes.remainder(60));
    String s = twoDigits(d.inSeconds.remainder(60));
    return "$h$m:$s";
  }
}
