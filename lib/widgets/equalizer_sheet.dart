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
    final player = context.watch<PlayerProvider>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Equalizer',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              Switch.adaptive(
                value: player.equalizerEnabled,
                activeColor: colorScheme.primary,
                onChanged: (value) => player.toggleEqualizer(value),
              ),
            ],
          ),
          const SizedBox(height: 32),
          if (player.equalizerBands.isEmpty)
            const Center(child: Text('Connecting to audio engine...'))
          else
            SizedBox(
              height: 250,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: player.equalizerBands.length,
                itemBuilder: (context, index) {
                  final band = player.equalizerBands[index];
                  return _EqualizerSlider(
                    index: index,
                    freq: band.centerFrequency,
                    gain: band.gain,
                    enabled: player.equalizerEnabled,
                    onChanged: (newGain) => player.setBandGain(index, newGain),
                  );
                },
              ),
            ),
          const SizedBox(height: 32),
          // Presets row (Simple implementation)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                'Normal', 'Pop', 'Rock', 'Jazz', 'Classical', 'Dance'
              ].map((preset) => Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(preset),
                  selected: false,
                  onSelected: (_) {
                    // TODO: Implement actual preset values if needed
                  },
                ),
              )).toList(),
            ),
          ),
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
        ? '${(freq / 1000).toStringAsFixed(1)}k' 
        : '${freq.toInt()}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        children: [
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
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface.withValues(alpha: enabled ? 0.7 : 0.3),
            ),
          ),
          Text(
            '${gain.toInt()}dB',
            style: TextStyle(
              fontSize: 10,
              color: colorScheme.primary.withValues(alpha: enabled ? 0.9 : 0.3),
            ),
          ),
        ],
      ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.2),
    );
  }
}
