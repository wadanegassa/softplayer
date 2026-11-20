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
import '../widgets/sleep_timer_sheet.dart';
import '../widgets/equalizer_sheet.dart';
import '../models/media_model.dart';
import '../services/lyrics_service.dart';
import 'package:on_audio_query/on_audio_query.dart';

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
                          const _PlaybackControls(),

                          const Spacer(flex: 1),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 60,
                      left: 16,
                      child: _EqIconButton(
                        onPressed: () => _showEqualizerDialog(context),
                      ),
                    ),
                    Positioned(
                      top: 60, // Just below top bar
                      right: 16,
                      child: _SleepTimerIconButton(
                        onPressed: () => _showSleepTimerDialog(context),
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
            } else if (value == 1) {
              _showLyricsSheet(context, media);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 0,
              child: _buildPopupItem(context, Icons.speed_rounded, 'Playback Speed', false),
            ),
            PopupMenuItem(
              value: 1,
              child: _buildPopupItem(context, Icons.lyrics_rounded, 'Lyrics', false),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showLyricsSheet(BuildContext context, MediaModel media) async {
    final theme = Theme.of(context);
    final result = await LyricsService.loadForPath(media.path);

    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.75,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lyrics',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  result.isEmpty
                      ? 'Add a .lrc or .txt file next to this track'
                      : (result.isSynced ? 'Synced lyrics' : 'Plain lyrics'),
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: result.isEmpty
                      ? Center(
                          child: Text(
                            'No lyrics found',
                            style: TextStyle(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                        )
                      : result.isSynced
                          ? StreamBuilder<Duration>(
                              stream: AudioService.position,
                              builder: (context, snap) {
                                final pos = snap.data ?? Duration.zero;
                                final active = LyricsService.activeIndex(
                                  result.lines,
                                  pos,
                                );
                                return ListView.builder(
                                  itemCount: result.lines.length,
                                  itemBuilder: (context, i) {
                                    final line = result.lines[i];
                                    final isActive = i == active;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      child: Text(
                                        line.text,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: isActive ? 20 : 16,
                                          fontWeight: isActive
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          color: isActive
                                              ? theme.colorScheme.primary
                                              : theme.colorScheme.onSurface
                                                  .withValues(alpha: 0.45),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            )
                          : ListView.builder(
                              itemCount: result.lines.length,
                              itemBuilder: (context, i) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: Text(
                                    result.lines[i].text,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.8),
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}

/// Equalizer icon button.
class _EqIconButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _EqIconButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final eqEnabled = context.select<PlayerProvider, bool>((p) => p.eqEnabled);

    return IconButton(
      icon: Icon(
        Icons.tune_rounded,
        color: eqEnabled ? colorScheme.primary : colorScheme.onSurface.withValues(alpha: 0.6),
        size: 24,
      ),
      onPressed: onPressed,
      tooltip: 'Equalizer',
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

    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      color: theme.scaffoldBackgroundColor,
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
    return Selector<PlayerProvider, bool>(
      selector: (_, p) => p.isPlaying,
      builder: (context, isPlaying, _) {
        if (isPlaying) {
          _rotationController.repeat();
        } else {
          _rotationController.stop();
        }

        return Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenHeight = MediaQuery.of(context).size.height;
              double maxArtworkSize = 400.0;
              if (screenHeight < 650) {
                maxArtworkSize = 180.0;
              } else if (screenHeight < 750) {
                maxArtworkSize = 250.0;
              } else if (screenHeight < 850) {
                maxArtworkSize = 320.0;
              }
              final outerSize = math.min(constraints.maxWidth * 0.85, maxArtworkSize);
              final artSize = outerSize * 0.72;

              return Selector<ThemeProvider, Color>(
                selector: (_, tp) => tp.dominantColor,
                builder: (context, dominantColor, _) {
                  final beatColor = dominantColor == const Color(0xFF1E1E1E)
                      ? Theme.of(context).colorScheme.primary
                      : dominantColor;

                  return Hero(
                    tag: 'art-${widget.media.id}',
                    child: RepaintBoundary(
                      child: SizedBox(
                        width: outerSize,
                        height: outerSize,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Beat visualizer ring — always shown
                            AudioBeatAnimation(
                              size: outerSize,
                              color: beatColor,
                              isPlaying: isPlaying,
                            ),

                            // Rotating artwork disc
                            RotationTransition(
                              turns: _rotationController,
                              child: Container(
                                width: artSize,
                                height: artSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: beatColor.withValues(alpha: 0.4),
                                      blurRadius: 30,
                                      spreadRadius: 6,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: _buildArtwork(context, artSize, beatColor),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ).animate().scale(
              duration: 600.ms,
              curve: Curves.easeOutBack,
            );
      },
    );
  }

  Widget _buildArtwork(BuildContext context, double size, Color fallbackColor) {
    final media = widget.media;
    final numericId = int.tryParse(media.id);

    if (numericId != null) {
      // Local audio — use QueryArtworkWidget (same source as list tile)
      return QueryArtworkWidget(
        id: numericId,
        type: ArtworkType.AUDIO,
        artworkWidth: size,
        artworkHeight: size,
        artworkFit: BoxFit.cover,
        artworkBorder: BorderRadius.zero,
        keepOldArtwork: true,
        nullArtworkWidget: _buildFallbackIcon(size, fallbackColor),
      );
    }

    if (media.artPath != null) {
      if (media.artPath!.startsWith('http://') || media.artPath!.startsWith('https://')) {
        return Image.network(
          media.artPath!,
          fit: BoxFit.cover,
          width: size,
          height: size,
          errorBuilder: (_, _, _) => _buildFallbackIcon(size, fallbackColor),
        );
      }
      return Image.file(
        File(media.artPath!),
        fit: BoxFit.cover,
        width: size,
        height: size,
        cacheWidth: 800,
        cacheHeight: 800,
        errorBuilder: (_, _, _) => _buildFallbackIcon(size, fallbackColor),
      );
    }

    return _buildFallbackIcon(size, fallbackColor);
  }

  Widget _buildFallbackIcon(double size, Color color) {
    return Container(
      width: size,
      height: size,
      color: color.withValues(alpha: 0.15),
    );
  }
}

class _SongInfo extends StatelessWidget {
  final MediaModel media;
  final Color textColor;

  const _SongInfo({required this.media, required this.textColor});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final titleSize = screenHeight < 650 ? 18.0 : (screenHeight < 750 ? 20.0 : 24.0);
    final artistSize = screenHeight < 650 ? 13.0 : (screenHeight < 750 ? 14.0 : 16.0);
    final spacing = screenHeight < 650 ? 4.0 : 8.0;

    return Column(
      children: [
        Text(
          media.title,
          style: TextStyle(
            color: textColor,
            fontSize: titleSize,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: spacing),
        Text(
          media.artist,
          style: TextStyle(
            color: textColor.withValues(alpha: 0.6),
            fontSize: artistSize,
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
  const _PlaybackControls();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final screenHeight = MediaQuery.of(context).size.height;
    final playBtnSize = screenHeight < 650 ? 56.0 : 76.0;
    final playIconSize = screenHeight < 650 ? 36.0 : 48.0;
    final sideBtnSize = screenHeight < 650 ? 32.0 : 40.0;

    return Selector<PlayerProvider, (bool, bool, AudioServiceRepeatMode)>(
      selector: (_, p) => (p.isPlaying, p.shuffleMode, p.repeatMode),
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
              icon: repeatMode == AudioServiceRepeatMode.one
                  ? Icons.repeat_one_rounded
                  : Icons.repeat_rounded,
              color: repeatMode != AudioServiceRepeatMode.none
                  ? colorScheme.primary
                  : textColor.withValues(alpha: 0.5),
              onPressed: () => context.read<PlayerProvider>().toggleRepeat(),
            ),
            _buildAnimatedIconButton(
              context,
              icon: Icons.skip_previous_rounded,
              color: textColor,
              size: sideBtnSize,
              onPressed: () => context.read<PlayerProvider>().skipToPrevious(),
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                final p = context.read<PlayerProvider>();
                p.isPlaying ? p.pause() : p.play();
              },
              child: Container(
                width: playBtnSize,
                height: playBtnSize,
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
                  size: playIconSize,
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
              size: sideBtnSize,
              onPressed: () => context.read<PlayerProvider>().skipToNext(),
            ),
            _buildAnimatedIconButton(
              context,
              icon: Icons.shuffle_rounded,
              color: shuffleMode
                  ? colorScheme.primary
                  : textColor.withValues(alpha: 0.5),
              onPressed: () => context.read<PlayerProvider>().toggleShuffle(),
            ),
          ],
        );
      },
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2);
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
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => const SleepTimerSheet(),
  );
}

void _showEqualizerDialog(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => const EqualizerSheet(),
  );
}

void _showSpeedDialog(BuildContext context) {
  final player = context.read<PlayerProvider>();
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
                  final isSelected = player.speed == speed;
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
                        player.setSpeed(speed);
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

void _showQueueBottomSheet(BuildContext context) {
  final player = context.read<PlayerProvider>();
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: theme.scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    builder: (context) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: StreamBuilder<List<MediaItem>>(
          stream: player.audioHandler.queue,
          builder: (context, snapshot) {
            final queue = List<MediaItem>.from(snapshot.data ?? []);
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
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
                        '${queue.length} Songs · Drag to reorder',
                        style: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ReorderableListView.builder(
                      itemCount: queue.length,
                      onReorder: (oldIndex, newIndex) {
                        if (newIndex > oldIndex) newIndex -= 1;
                        player.moveQueueItem(oldIndex, newIndex);
                      },
                      itemBuilder: (context, index) {
                        final item = queue[index];
                        final isCurrent = index ==
                            player.audioHandler.playbackState.value.queueIndex;
                        return ListTile(
                          key: ValueKey('${item.id}_$index'),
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
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(Icons.music_note),
                                    ),
                                  )
                                : const Icon(Icons.music_note),
                          ),
                          title: Text(
                            item.title,
                            style: TextStyle(
                              color: isCurrent
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            item.artist ?? 'Unknown',
                            style: TextStyle(
                              color:
                                  colorScheme.onSurface.withValues(alpha: 0.5),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isCurrent)
                                Icon(Icons.bar_chart,
                                    color: colorScheme.primary),
                              const SizedBox(width: 8),
                              Icon(Icons.drag_handle_rounded,
                                  color: colorScheme.onSurface
                                      .withValues(alpha: 0.35)),
                            ],
                          ),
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
        ),
      );
    },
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


