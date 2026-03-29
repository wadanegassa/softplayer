import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class EqualizerSheet extends StatelessWidget {
  const EqualizerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    context.select<PlayerProvider, String>((p) {
      final bands = p.equalizerBands.map((b) => b.gain.toStringAsFixed(2)).join(',');
      return '${p.equalizerEnabled}_${p.currentPreset}_$bands';
    });
    final player = context.read<PlayerProvider>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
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
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Equalizer',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    player.currentPreset,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => player.resetEQ(),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reset'),
                    style: TextButton.styleFrom(
                      foregroundColor: colorScheme.onSurface.withValues(alpha: 0.5),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch.adaptive(
                    value: player.equalizerEnabled,
                    activeTrackColor: colorScheme.primary,
                    onChanged: (value) => player.toggleEqualizer(value),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Frequency Bands
          if (player.equalizerBands.isEmpty)
            const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          else
            SizedBox(
              height: 220,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(player.equalizerBands.length, (index) {
                  final band = player.equalizerBands[index];
                  return _EqualizerSlider(
                    index: index,
                    freq: band.centerFrequency,
                    gain: band.gain,
                    enabled: player.equalizerEnabled,
                    onChanged: (newGain) => player.setBandGain(index, newGain),
                  );
                }),
              ),
            ),
          
          const SizedBox(height: 32),
          
          // Presets
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                'Normal', 'Pop', 'Rock', 'Jazz', 'Classical', 'Dance', 'Heavy Metal'
              ].map((preset) => Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(preset),
                  selected: player.currentPreset == preset,
                  selectedColor: colorScheme.primary.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: player.currentPreset == preset ? colorScheme.primary : colorScheme.onSurface,
                    fontWeight: player.currentPreset == preset ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    if (selected) player.applyPreset(preset);
                  },
                ),
              )).toList(),
            ),
          ),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _EqualizerSlider extends StatelessWidget {
  final int index;
  final double freq;
  final double gain;
  final bool enabled;
  final Function(double) onChanged;

  const _EqualizerSlider({
    required this.index,
    required this.freq,
    required this.gain,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final String freqLabel = freq >= 1000 
        ? '${(freq / 1000).toStringAsFixed(frequencyLabelPrecision(freq))}k' 
        : '${freq.toInt()}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: Column(
        children: [
          Text(
            '${gain > 0 ? '+' : ''}${gain.toInt()}',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary.withValues(alpha: enabled ? 0.9 : 0.3),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RotatedBox(
              quarterTurns: 3,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                  activeTrackColor: colorScheme.primary,
                  inactiveTrackColor: colorScheme.onSurface.withValues(alpha: 0.1),
                  thumbColor: colorScheme.primary,
                ),
                child: Slider(
                  value: gain,
                  min: -15.0,
                  max: 15.0,
                  onChanged: enabled ? onChanged : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            freqLabel,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface.withValues(alpha: enabled ? 0.7 : 0.3),
            ),
          ),
        ],
      ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1),
    );
  }

  int frequencyLabelPrecision(double freq) {
      if (freq % 1000 == 0) return 0;
      return 1;
  }
}
