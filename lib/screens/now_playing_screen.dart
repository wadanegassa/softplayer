import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audio_service/audio_service.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/audio_beat_animation.dart';
import '../widgets/equalizer_sheet.dart';
import '../models/media_model.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  bool _showPlaylistOptions = false;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;

    return Selector<PlayerProvider, MediaModel?>(
      selector: (_, p) => p.currentMedia,
      builder: (context, media, child) {
        if (media == null) {
          return Scaffold(backgroundColor: theme.scaffoldBackgroundColor);
        }

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: Stack(
            children: [
              // Dynamic Background
              const _DynamicBackground(),

              SafeArea(
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        children: [
                          _buildTopBar(context, media, textColor, colorScheme),

                          const Spacer(flex: 2),

                          // Album Art with transitions
                          _RotatingArtwork(media: media),

                          const Spacer(flex: 1),

                          // Song Info
                          _SongInfo(media: media, textColor: textColor),

                          const Spacer(flex: 1),

                          // Progress Bar
                          const _ProgressBar(),

                          const SizedBox(height: 16),

                          // Controls
                          _PlaybackControls(
                            onTogglePlaylistOptions: () {
                              setState(() {
                                _showPlaylistOptions = !_showPlaylistOptions;
                              });
                            },
                          ),

                          const Spacer(flex: 1),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 60, // Just below top bar
                      right: 16,
                      child: _SleepTimerIconButton(
                        onPressed: () => _showSleepTimerDialog(context),
                      ),
                    ),
                    if (_showPlaylistOptions)
                      _buildVerticalPlaylistControls(context),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVerticalPlaylistControls(BuildContext context) {
    return Selector<PlayerProvider, (bool, int)>(
      selector: (_, p) {
        final r = p.repeatMode;
        final repeatCode = r == AudioServiceRepeatMode.one
            ? 2
            : (r != AudioServiceRepeatMode.none ? 1 : 0);
        return (p.shuffleMode, repeatCode);
      },
      builder: (context, data, _) {
        final shuffle = data.$1;
        final repeatCode = data.$2;
        return Positioned(
          bottom: 120,
          left: 32,
          child: Column(
            children: [
              _buildCircularOption(
                context,
                icon: Icons.shuffle_rounded,
                isActive: shuffle,
                onTap: () {
                  context.read<PlayerProvider>().toggleShuffle();
                  setState(() => _showPlaylistOptions = false);
                },
              ),
              const SizedBox(height: 16),
              _buildCircularOption(
                context,
                icon: repeatCode == 2
                    ? Icons.repeat_one_rounded
                    : Icons.repeat_rounded,
                isActive: repeatCode != 0,
                onTap: () {
                  context.read<PlayerProvider>().toggleRepeat();
                  setState(() => _showPlaylistOptions = false);
                },
              ),
            ],
          ).animate().slideY(begin: 0.2, end: 0).fadeIn(),
        );
      },
    );
  }

  Widget _buildCircularOption(BuildContext context, {
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? colorScheme.primary : colorScheme.surfaceContainerHighest,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.black : colorScheme.onSurface,
          size: 26,
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, MediaModel media, Color textColor,
      ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        Expanded(
          child: Center(
            child: Text(
              'Now Playing',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        IconButton(
          icon: Icon(
            media.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: media.isFavorite ? colorScheme.primary : textColor,
          ),
          onPressed: () {
            context.read<PlayerProvider>().toggleFavorite(
              context.read<PlaylistProvider>(),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.queue_music),
          color: textColor,
          onPressed: () => _showQueueBottomSheet(context),
        ),
        PopupMenuButton<int>(
          icon: Icon(Icons.more_vert, color: textColor),
          onSelected: (value) {
            if (value == 0) {
              _showSpeedDialog(context);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 0,
              child: _buildPopupItem(context, Icons.speed_rounded, 'Playback Speed', false),
            ),
          ],
        ),
      ],
    );
  }

}

/// Sleep timer UI without subscribing to every playback position tick.
class _SleepTimerIconButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _SleepTimerIconButton({required this.onPressed});

  @override
  State<_SleepTimerIconButton> createState() => _SleepTimerIconButtonState();
}

class _SleepTimerIconButtonState extends State<_SleepTimerIconButton> {
  Timer? _minuteRefresh;
  late final VoidCallback _listener;
  PlayerProvider? _player;

  @override
  void initState() {
    super.initState();
    _player = context.read<PlayerProvider>();
    _listener = _onPlayerTick;
    _player!.addListener(_listener);
    _syncTimer(_player!);
  }

  void _onPlayerTick() {
    _syncTimer(context.read<PlayerProvider>());
  }

  void _syncTimer(PlayerProvider player) {
    _minuteRefresh?.cancel();
    if (player.sleepTimerEndTime != null) {
      _minuteRefresh = Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) setState(() {});
      });
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _minuteRefresh?.cancel();
    _player?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final end = player.sleepTimerEndTime;
    final isActive = end != null;
    final remaining = player.sleepTimerRemaining;

    return IconButton(
      icon: Stack(
        alignment: Alignment.topRight,
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.timer_outlined,
            color: isActive
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.6),
            size: 24,
          ),
          if (isActive && remaining != null)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 10, minHeight: 10),
                child: Text(
                  '${remaining.inMinutes.clamp(0, 999)}m',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 6,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
      onPressed: widget.onPressed,
    );
  }
}



class _DynamicBackground extends StatelessWidget {
  const _DynamicBackground();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Selector<ThemeProvider, Color>(
      selector: (_, tp) => tp.dominantColor,
      builder: (context, dominantColor, _) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                dominantColor.withValues(
                  alpha: isDark ? 0.6 : 0.3,
                ),
                theme.scaffoldBackgroundColor,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RotatingArtwork extends StatefulWidget {
  final MediaModel media;
  const _RotatingArtwork({required this.media});

  @override
  State<_RotatingArtwork> createState() => _RotatingArtworkState();
}

class _RotatingArtworkState extends State<_RotatingArtwork>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );
    _updateRotation();
  }

  void _updateRotation() {
    final isPlaying = context.read<PlayerProvider>().isPlaying;
    if (isPlaying) {
      _rotationController.repeat();
    } else {
      _rotationController.stop();
    }
  }

  @override
  void didUpdateWidget(covariant _RotatingArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateRotation();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    // Use Selector to only rebuild when isPlaying changes to control rotation
    return Selector<PlayerProvider, bool>(
      selector: (_, p) => p.isPlaying,
      builder: (context, isPlaying, child) {
        if (isPlaying) {
          _rotationController.repeat();
        } else {
          _rotationController.stop();
        }
        return child!;
      },
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = math.min(constraints.maxWidth * 0.85, 400.0);
            return Hero(
              tag: 'art-${widget.media.id}',
              child: Selector<ThemeProvider, Color>(
                selector: (_, tp) => tp.dominantColor,
                builder: (context, dominantColor, child) {
                  return RepaintBoundary(
                    child: RotationTransition(
                      turns: _rotationController,
                      child: Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: dominantColor.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 40,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: child,
                      ),
                    ),
                  );
                },
                child: ClipOval(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    child: widget.media.artPath != null
                        ? Image.file(
                            File(widget.media.artPath!),
                            key: ValueKey(widget.media.artPath),
                            fit: BoxFit.cover,
                            width: size,
                            height: size,
                            cacheWidth: 800,
                            cacheHeight: 800,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildPlaceholder(context, size),
                          )
                        : _buildPlaceholder(context, size),
                  ),
                ),
              ),
            );
          },
        ),
      ).animate().scale(
            duration: 600.ms,
            curve: Curves.easeOutBack,
          ),
    );
  }

  Widget _buildPlaceholder(BuildContext context, double size) {
    return Selector<PlayerProvider, bool>(
      selector: (_, p) => p.isPlaying,
      builder: (context, isPlaying, _) =>
          AudioBeatAnimation(size: size, isPlaying: isPlaying),
    );
  }
}

class _SongInfo extends StatelessWidget {
  final MediaModel media;
  final Color textColor;

  const _SongInfo({required this.media, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          media.title,
          style: TextStyle(
            color: textColor,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          media.artist,
          style: TextStyle(
            color: textColor.withValues(alpha: 0.6),
            fontSize: 16,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ).animate().fadeIn(delay: 300.ms, duration: 500.ms).slideY(begin: 0.2);
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;

    return Selector<PlayerProvider, (Duration, Duration)>(
      selector: (_, p) => (p.position, p.duration),
      builder: (context, data, _) {
        final position = data.$1;
        final duration = data.$2;

        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: colorScheme.primary,
                inactiveTrackColor: textColor.withValues(alpha: 0.1),
                thumbColor: colorScheme.primary,
              ),
              child: Slider(
                value: position.inMilliseconds.toDouble().clamp(
                      0.0,
                      duration.inMilliseconds.toDouble() > 0
                          ? duration.inMilliseconds.toDouble()
                          : 1.0,
                    ),
                max: duration.inMilliseconds.toDouble() > 0
                    ? duration.inMilliseconds.toDouble()
                    : 1.0,
                onChanged: (value) {
                  context.read<PlayerProvider>().seek(Duration(milliseconds: value.toInt()));
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(position),
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    _formatDuration(duration),
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PlaybackControls extends StatelessWidget {
  final VoidCallback onTogglePlaylistOptions;
  const _PlaybackControls({required this.onTogglePlaylistOptions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;

    return Selector<PlayerProvider, (bool, bool, AudioServiceRepeatMode, bool)>(
      selector: (_, p) => (p.isPlaying, p.shuffleMode, p.repeatMode, p.equalizerEnabled),
      builder: (context, data, _) {
        final isPlaying = data.$1;
        final shuffleMode = data.$2;
        final repeatMode = data.$3;
        final eqEnabled = data.$4;

        final inverseTextColor =
            theme.brightness == Brightness.dark ? Colors.black : Colors.white;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildAnimatedIconButton(
              context,
              icon: _getPlaylistModeIcon(shuffleMode, repeatMode),
              color: (shuffleMode || repeatMode != AudioServiceRepeatMode.none)
                  ? colorScheme.primary
                  : textColor.withValues(alpha: 0.5),
              badge: repeatMode == AudioServiceRepeatMode.one ? '1' : null,
              onPressed: onTogglePlaylistOptions,
            ),
            _buildAnimatedIconButton(
              context,
              icon: Icons.skip_previous_rounded,
              color: textColor,
              size: 40,
              onPressed: () => context.read<PlayerProvider>().skipToPrevious(),
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                final p = context.read<PlayerProvider>();
                p.isPlaying ? p.pause() : p.play();
              },
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.primary,
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: 48,
                  color: inverseTextColor,
                ),
              ),
            ).animate(target: isPlaying ? 1 : 0).scale(
                  begin: const Offset(0.9, 0.9),
                  end: const Offset(1.1, 1.1),
                  duration: 400.ms,
                  curve: Curves.elasticOut,
                ),
            _buildAnimatedIconButton(
              context,
              icon: Icons.skip_next_rounded,
              color: textColor,
              size: 40,
              onPressed: () => context.read<PlayerProvider>().skipToNext(),
            ),
            _buildAnimatedIconButton(
              context,
              icon: Icons.tune,
              color: eqEnabled
                  ? colorScheme.primary
                  : textColor.withValues(alpha: 0.5),
              onPressed: () => _showEqualizer(context),
            ),
          ],
        );
      },
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2);
  }

  IconData _getPlaylistModeIcon(bool shuffle, AudioServiceRepeatMode repeat) {
    if (shuffle) return Icons.shuffle_rounded;
    if (repeat == AudioServiceRepeatMode.one) return Icons.repeat_one_rounded;
    if (repeat == AudioServiceRepeatMode.all) return Icons.repeat_rounded;
    return Icons.playlist_play_rounded;
  }
}

// Helper methods as top-level private functions to be shared across classes in this file

Widget _buildAnimatedIconButton(
  BuildContext context, {
  required IconData icon,
  required Color color,
  double size = 24,
  String? badge,
  required VoidCallback onPressed,
}) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;

  return Stack(
    alignment: Alignment.topRight,
    children: [
      IconButton(
        icon: Icon(icon, color: color, size: size),
        onPressed: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
      ).animate().scale(
            begin: const Offset(1, 1),
            end: const Offset(1.1, 1.1),
            duration: 200.ms,
            curve: Curves.easeOut,
          ),
      if (badge != null)
        Positioned(
          right: 4,
          top: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
    ],
  );
}

String _formatDuration(Duration d) {
  final hours = d.inHours;
  final minutes = d.inMinutes.remainder(60);
  final seconds = d.inSeconds.remainder(60);

  String twoDigits(int n) => n.toString().padLeft(2, "0");

  if (hours > 0) {
    return "$hours:${twoDigits(minutes)}:${twoDigits(seconds)}";
  } else {
    return "$minutes:${twoDigits(seconds)}";
  }
}

void _showSleepTimerDialog(BuildContext context) {
  final player = context.read<PlayerProvider>();
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) {
      double selectedMinutes = 30.0;
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final remaining = player.sleepTimerRemaining;
          final isActive = remaining != null;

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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.timer_outlined, color: colorScheme.primary, size: 28),
                        const SizedBox(width: 12),
                        Text(
                          'Sleep Timer',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ).animate(onPlay: (c) => c.repeat(reverse: true))
                             .fadeIn(duration: 500.ms).fadeOut(duration: 500.ms),
                            const SizedBox(width: 6),
                            const Text(
                              'Active',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                if (isActive) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark ? Colors.white.withValues(alpha: 0.05) : colorScheme.primary.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Player will stop in',
                          style: TextStyle(
                            color: colorScheme.onSurface.withValues(alpha: 0.5),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatDuration(remaining),
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                Text(
                  'Set Duration: ${selectedMinutes.toInt()} Minutes',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                    fontSize: 14,
                  ),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                    activeTrackColor: colorScheme.primary,
                    inactiveTrackColor: colorScheme.onSurface.withValues(alpha: 0.1),
                    thumbColor: colorScheme.primary,
                  ),
                  child: Slider(
                    value: selectedMinutes,
                    min: 5.0,
                    max: 120.0,
                    divisions: 23,
                    onChanged: (val) {
                      setSheetState(() {
                        selectedMinutes = val;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [15, 30, 45, 60, 90, 120].map((mins) {
                      final isSelected = selectedMinutes.toInt() == mins;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          showCheckmark: false,
                          label: Text('$mins min'),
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
                            setSheetState(() {
                              selectedMinutes = mins.toDouble();
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    if (isActive) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            player.setSleepTimer(null);
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.redAccent),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text('Turn Off', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          player.setSleepTimer(Duration(minutes: selectedMinutes.toInt()));
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        child: Text(
                          isActive ? 'Update Timer' : 'Start Timer',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      );
    },
  );
}

void _showSpeedDialog(BuildContext context) {
  final player = context.read<PlayerProvider>();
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
                selected: player.speed == speed,
                onSelected: (_) {
                  player.setSpeed(speed);
                  Navigator.pop(context);
                },
              )).toList(),
            ),
          ],
        ),
      );
    },
  );
}

void _showQueueBottomSheet(BuildContext context) {
  final player = context.read<PlayerProvider>();
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;

  showModalBottomSheet(
    context: context,
    backgroundColor: theme.scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    builder: (context) {
      return StreamBuilder<List<MediaItem>>(
        stream: player.audioHandler.queue,
        builder: (context, snapshot) {
          final queue = snapshot.data ?? [];
          return Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Up Next',
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${queue.length} Songs',
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    itemCount: queue.length,
                    itemBuilder: (context, index) {
                      final item = queue[index];
                      final isCurrent = index == player.audioHandler.playbackState.value.queueIndex;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: colorScheme.surfaceContainerHighest,
                          ),
                          child: item.artUri != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.file(
                                  File(item.artUri!.toFilePath()),
                                  fit: BoxFit.cover,
                                  cacheWidth: 150,
                                  cacheHeight: 150,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.music_note),
                                ),
                                )
                              : const Icon(Icons.music_note),
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            color: isCurrent ? colorScheme.primary : colorScheme.onSurface,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          item.artist ?? 'Unknown',
                          style: TextStyle(
                            color: colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: isCurrent
                            ? Icon(Icons.bar_chart, color: colorScheme.primary)
                            : null,
                        onTap: () {
                          player.audioHandler.skipToQueueItem(index);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

void _showEqualizer(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => const EqualizerSheet(),
  );
}

Widget _buildPopupItem(
    BuildContext context, IconData icon, String title, bool isActive) {
  final theme = Theme.of(context);
  return Row(
    children: [
      Icon(
        icon,
        color: isActive ? theme.colorScheme.primary : theme.colorScheme.onSurface,
        size: 20,
      ),
      const SizedBox(width: 12),
      Text(title),
    ],
  );
}


