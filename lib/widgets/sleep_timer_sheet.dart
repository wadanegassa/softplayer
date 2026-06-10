import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../providers/video_player_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SleepTimerSheet extends StatefulWidget {
  final bool isVideo;
  const SleepTimerSheet({super.key, this.isVideo = false});

  @override
  State<SleepTimerSheet> createState() => _SleepTimerSheetState();
}

class _SleepTimerSheetState extends State<SleepTimerSheet> {
  Timer? _timer;
  double _selectedMinutes = 30.0;
  bool _hasSetInitialMinutes = false;

  @override
  void initState() {
    super.initState();
    // Start periodic timer to refresh the remaining countdown
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final remaining = widget.isVideo
        ? context.read<VideoPlayerProvider>().sleepTimerRemaining
        : context.read<PlayerProvider>().sleepTimerRemaining;
    final isActive = remaining != null;

    if (!_hasSetInitialMinutes) {
      if (isActive) {
        _selectedMinutes = remaining.inMinutes.toDouble().clamp(5.0, 120.0);
      }
      _hasSetInitialMinutes = true;
    }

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
      child: SingleChildScrollView(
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
            'Set Duration: ${_selectedMinutes.toInt()} Minutes',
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
              value: _selectedMinutes,
              min: 5.0,
              max: 120.0,
              divisions: 23,
              onChanged: (val) {
                setState(() {
                  _selectedMinutes = val;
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
                final isSelected = _selectedMinutes.toInt() == mins;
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
                      setState(() {
                        _selectedMinutes = mins.toDouble();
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
                      if (widget.isVideo) {
                        context.read<VideoPlayerProvider>().setSleepTimer(null);
                      } else {
                        context.read<PlayerProvider>().setSleepTimer(null);
                      }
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
                    if (widget.isVideo) {
                      context.read<VideoPlayerProvider>().setSleepTimer(_selectedMinutes.toInt());
                    } else {
                      context.read<PlayerProvider>().setSleepTimer(Duration(minutes: _selectedMinutes.toInt()));
                    }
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
    ),
  );
  }
}
