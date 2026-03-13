import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audio_service/audio_service.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/audio_beat_animation.dart';
import '../models/media_model.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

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
                child: Padding(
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
                      const _PlaybackControls(),

                      const Spacer(flex: 2),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, MediaModel media, Color textColor,
      ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: Icon(Icons.keyboard_arrow_down, color: textColor, size: 30),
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
              _showSleepTimerDialog(context);
            } else if (value == 1) {
              _showSpeedDialog(context);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 0,
              child: _buildPopupItem(
                context,
                Icons.nights_stay,
                'Sleep Timer',
                context.read<PlayerProvider>().sleepTimerRemaining != null,
              ),
            ),
            PopupMenuItem(
              value: 1,
              child: _buildPopupItem(context, Icons.speed, 'Playback Speed', false),
            ),
          ],
        ),
      ],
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
                value: position.inSeconds.toDouble().clamp(
                      0.0,
                      duration.inSeconds.toDouble() > 0
                          ? duration.inSeconds.toDouble()
                          : 1.0,
                    ),
                max: duration.inSeconds.toDouble() > 0
                    ? duration.inSeconds.toDouble()
                    : 1.0,
                onChanged: (value) {
                  context.read<PlayerProvider>().seek(Duration(seconds: value.toInt()));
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
  const _PlaybackControls();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;

    return Selector<PlayerProvider,
        (bool, bool, AudioServiceRepeatMode, bool, double)>(
      selector: (_, p) =>
          (p.isPlaying, p.shuffleMode, p.repeatMode, p.isPlaying, p.speed),
      builder: (context, data, _) {
        final isPlaying = data.$1;
        final shuffleMode = data.$2;
        final repeatMode = data.$3;

        final inverseTextColor =
            theme.brightness == Brightness.dark ? Colors.black : Colors.white;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildAnimatedIconButton(
              context,
              icon: Icons.shuffle,
              color: shuffleMode
                  ? colorScheme.primary
                  : textColor.withValues(alpha: 0.5),
              onPressed: () => context.read<PlayerProvider>().toggleShuffle(),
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
                Feedback.forTap(context);
                final p = context.read<PlayerProvider>();
                p.isPlaying ? p.pause() : p.play();
              },
              child: Container(
                width: 80,
                height: 80,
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
                  size: 50,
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
              icon: _getRepeatIcon(repeatMode),
              color: repeatMode != AudioServiceRepeatMode.none
                  ? colorScheme.primary
                  : textColor.withValues(alpha: 0.5),
              onPressed: () => context.read<PlayerProvider>().toggleRepeat(),
            ),
          ],
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2);
      },
    );
  }
}

// Helper methods as top-level private functions to be shared across classes in this file

Widget _buildAnimatedIconButton(
  BuildContext context, {
  required IconData icon,
  required Color color,
  double size = 24,
  required VoidCallback onPressed,
}) {
  return IconButton(
    icon: Icon(icon, color: color, size: size),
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

IconData _getRepeatIcon(AudioServiceRepeatMode mode) {
  switch (mode) {
    case AudioServiceRepeatMode.one:
      return Icons.repeat_one;
    default:
      return Icons.repeat;
  }
}

void _showSleepTimerDialog(BuildContext context) {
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
              'Sleep Timer',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (player.sleepTimerRemaining != null)
              Text(
                'Remaining: ${_formatDuration(player.sleepTimerRemaining!)}',
                style: const TextStyle(color: Colors.grey),
              ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              children: [5, 15, 30, 45, 60].map((mins) => ChoiceChip(
                label: Text('$mins min'),
                selected: false,
                onSelected: (_) {
                  player.setSleepTimer(Duration(minutes: mins));
                  Navigator.pop(context);
                },
              )).toList(),
            ),
            const SizedBox(height: 20),
            if (player.sleepTimerRemaining != null)
              TextButton(
                onPressed: () {
                  player.setSleepTimer(null);
                  Navigator.pop(context);
                },
                child: const Text('Turn Off', style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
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
