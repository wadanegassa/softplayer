import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';

class EqualizerSheet extends StatefulWidget {
  const EqualizerSheet({super.key});

  @override
  State<EqualizerSheet> createState() => _EqualizerSheetState();
}

class _EqualizerSheetState extends State<EqualizerSheet> {
  static const List<String> _bandLabels = [
    '31', '62', '125', '250', '500', '1k', '2k', '4k', '8k', '16k'
  ];

  static const List<String> _presets = [
    'Flat', 'Pop', 'Rock', 'Jazz', 'Classical', 'Bass Boost'
  ];

  static const List<List<double>> _presetValues = [
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [-2, 0, 2, 3, 4, 3, 2, 1, 0, -1],
    [3, 2, 1, 0, -1, -1, 0, 1, 2, 3],
    [2, 2, 2, 1, 0, 0, 1, 2, 2, 2],
    [0, 0, 0, 0, 0, 0, -1, -2, -3, -4],
    [5, 4, 3, 1, 0, 0, 0, 0, 0, 0],
  ];

  late List<double> _gains;
  late bool _enabled;
  final _curveKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final p = context.read<PlayerProvider>();
    _gains = List.from(p.eqGains);
    _enabled = p.eqEnabled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = colorScheme.onSurface;
    final subColor = textColor.withValues(alpha: 0.54);
    final mq = MediaQuery.of(context);
    final barAreaHeight = mq.size.height * 0.22;
    final barMaxHeight = barAreaHeight * 0.65;
    const barWidth = 6.0;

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
              Icon(Icons.tune_rounded, color: colorScheme.primary, size: 28),
              const SizedBox(width: 12),
              Text(
                'Equalizer',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              Switch(
                value: _enabled,
                activeTrackColor: colorScheme.primary,
                onChanged: (v) {
                  setState(() => _enabled = v);
                  context.read<PlayerProvider>().setEqEnabled(v);
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (!_enabled)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                'Equalizer is disabled',
                style: TextStyle(color: subColor, fontSize: 15),
              ),
            )
          else ...[
            GestureDetector(
              onVerticalDragUpdate: (d) {
                final box = _curveKey.currentContext?.findRenderObject() as RenderBox?;
                if (box == null) return;
                final localPos = box.globalToLocal(d.globalPosition);
                final totalWidth = box.size.width;
                final bandWidth = totalWidth / 10;
                final bandIndex = (localPos.dx / bandWidth).clamp(0, 9).toInt();
                final newGain = (_gains[bandIndex] - d.delta.dy / 4)
                    .clamp(-20.0, 20.0);
                _gains[bandIndex] = newGain;
                context.read<PlayerProvider>().setEqBand(bandIndex, newGain);
                setState(() {});
              },
              child: SizedBox(
                key: _curveKey,
                height: barAreaHeight,
                child: CustomPaint(
                  painter: _EQCurvePainter(
                    gains: _gains,
                    color: colorScheme.primary,
                    backgroundColor: colorScheme.onSurface.withValues(alpha: 0.05),
                    gridColor: colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(10, (i) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Column(
                            children: [
                              const Spacer(),
                              Container(
                                width: double.infinity,
                                height: barAreaHeight * 0.72,
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  width: barWidth,
                                  height: ((_gains[i] + 20) / 40 * barMaxHeight).clamp(0.0, barMaxHeight),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _bandLabels[i],
                                style: TextStyle(
                                  color: subColor,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('+20dB', style: TextStyle(color: subColor, fontSize: 10)),
                Text('  0dB', style: TextStyle(color: subColor, fontSize: 10)),
                Text('-20dB', style: TextStyle(color: subColor, fontSize: 10)),
              ],
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: mq.size.height * 0.045,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: List.generate(_presets.length, (i) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(
                      _presets[i],
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    backgroundColor: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.white,
                    side: BorderSide(
                      color: colorScheme.onSurface.withValues(alpha: 0.1),
                    ),
                    onPressed: () {
                      final p = context.read<PlayerProvider>();
                      p.setEqPreset(_presetValues[i]);
                      setState(() {
                        _gains = List.from(_presetValues[i]);
                        _enabled = true;
                      });
                    },
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _EQCurvePainter extends CustomPainter {
  final List<double> gains;
  final Color color;
  final Color backgroundColor;
  final Color gridColor;

  _EQCurvePainter({
    required this.gains,
    required this.color,
    required this.backgroundColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Background
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = backgroundColor);

    // Grid lines
    for (int i = 0; i <= 4; i++) {
      final y = size.height / 4 * i;
      paint.color = gridColor;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (int i = 0; i < 10; i++) {
      final x = size.width / 9 * i;
      paint.color = gridColor;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Center line (0dB)
    final centerY = size.height / 2;
    paint.color = color.withValues(alpha: 0.3);
    canvas.drawLine(Offset(0, centerY), Offset(size.width, centerY), paint);

    // Curve
    if (gains.isEmpty) return;
    final path = Path();
    for (int i = 0; i < gains.length; i++) {
      final x = size.width / (gains.length - 1) * i;
      final y = centerY - (gains[i] / 20 * (size.height / 2 - 4));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final prevX = size.width / (gains.length - 1) * (i - 1);
        final prevY = centerY - (gains[i - 1] / 20 * (size.height / 2 - 4));
        final cpx = (prevX + x) / 2;
        path.cubicTo(cpx, prevY, cpx, y, x, y);
      }
    }

    paint.color = color;
    paint.strokeWidth = 2.5;
    canvas.drawPath(path, paint);

    // Dots
    for (int i = 0; i < gains.length; i++) {
      final x = size.width / (gains.length - 1) * i;
      final y = centerY - (gains[i] / 20 * (size.height / 2 - 4));
      canvas.drawCircle(
        Offset(x, y),
        4,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_EQCurvePainter old) => old.gains != gains;
}
