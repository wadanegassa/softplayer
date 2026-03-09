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
    final player = context.watch<PlayerProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeProvider = context.watch<ThemeProvider>();
    final media = player.currentMedia;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = colorScheme.onSurface;
    final inverseTextColor = isDark ? Colors.black : Colors.white;

    if (media == null) {
      return Scaffold(backgroundColor: theme.scaffoldBackgroundColor);
    }

    if (player.isPlaying) {
      _rotationController.repeat();
    } else {
      _rotationController.stop();
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Dynamic Gradient Background
          AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  themeProvider.dominantColor.withValues(
                    alpha: isDark ? 0.6 : 0.3,
                  ),
                  theme.scaffoldBackgroundColor,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  // App Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: textColor,
                          size: 30,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      Text(
                        'Now Playing',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          media.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: media.isFavorite
                              ? colorScheme.primary
                              : textColor,
                        ),
                        onPressed: () {
                          context.read<PlaylistProvider>().toggleFavorite(
                            media,
                          );
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.nights_stay_outlined,
                          color: player.sleepTimerRemaining != null
                              ? colorScheme.primary
                              : textColor,
                        ),
                        onPressed: () => _showSleepTimerDialog(context),
                      ),
                      IconButton(
                        icon: Icon(Icons.speed, color: textColor),
                        onPressed: () => _showSpeedDialog(context),
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),

                  // Album Art
                  Center(
                    child: Hero(
                      tag: 'art-${media.id}',
                      child: AnimatedBuilder(
                        animation: _rotationController,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _rotationController.value * 2 * math.pi,
                            child: child,
                          );
                        },
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.75,
                          height: MediaQuery.of(context).size.width * 0.75,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: themeProvider.dominantColor.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 40,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(200),
                            child: media.artPath != null
                                ? Image.file(
                                    File(media.artPath!),
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            _buildPlaceholder(context),
                                  )
                                : _buildPlaceholder(context),
                          ),
                        ),
                      ),
                    ),
                  ).animate().scale(
                    duration: 600.ms,
                    curve: Curves.easeOutBack,
                  ),

                  const Spacer(flex: 1),

                  // Song Info
                  Column(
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
                      )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 500.ms)
                      .slideY(begin: 0.2),

                  const Spacer(flex: 1),

                  // Progress Bar
                  Column(
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 4,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 14,
                          ),
                          activeTrackColor: colorScheme.primary,
                          inactiveTrackColor: textColor.withValues(alpha: 0.1),
                          thumbColor: colorScheme.primary,
                        ),
                        child: Slider(
                          value: player.position.inSeconds.toDouble(),
                          max: player.duration.inSeconds.toDouble() > 0
                              ? player.duration.inSeconds.toDouble()
                              : 1.0,
                          onChanged: (value) {
                            player.seek(Duration(seconds: value.toInt()));
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(player.position),
                              style: TextStyle(
                                color: textColor.withValues(alpha: 0.5),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              _formatDuration(player.duration),
                              style: TextStyle(
                                color: textColor.withValues(alpha: 0.5),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.shuffle,
                          color: player.shuffleMode
                              ? colorScheme.primary
                              : textColor.withValues(alpha: 0.5),
                        ),
                        onPressed: () => player.toggleShuffle(),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.skip_previous_rounded,
                          color: textColor,
                          size: 40,
                        ),
                        onPressed: () => player.skipToPrevious(),
                      ),
                      GestureDetector(
                        onTap: () =>
                            player.isPlaying ? player.pause() : player.play(),
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.primary,
                            boxShadow: [
                              BoxShadow(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Icon(
                            player.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 50,
                            color: inverseTextColor,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.skip_next_rounded,
                          color: textColor,
                          size: 40,
                        ),
                        onPressed: () => player.skipToNext(),
                      ),
                      IconButton(
                        icon: Icon(
                          _getRepeatIcon(player.repeatMode),
                          color:
                              player.repeatMode != AudioServiceRepeatMode.none
                              ? colorScheme.primary
                              : textColor.withValues(alpha: 0.5),
                        ),
                        onPressed: () => player.toggleRepeat(),
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final player = context.read<PlayerProvider>();
    return AudioBeatAnimation(size: 200, isPlaying: player.isPlaying);
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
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
                  selected: false, // For simplicity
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
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  IconData _getRepeatIcon(AudioServiceRepeatMode mode) {
    switch (mode) {
      case AudioServiceRepeatMode.one:
        return Icons.repeat_one;
      default:
        return Icons.repeat;
    }
  }
}
