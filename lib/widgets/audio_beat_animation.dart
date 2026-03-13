import 'package:flutter/material.dart';
import 'dart:math' as math;

class AudioBeatAnimation extends StatefulWidget {
  final double size;
  final Color? color;
  final bool isPlaying;

  const AudioBeatAnimation({
    super.key,
    this.size = 200,
    this.color,
    this.isPlaying = true,
  });

  @override
  State<AudioBeatAnimation> createState() => _AudioBeatAnimationState();
}

class _AudioBeatAnimationState extends State<AudioBeatAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(AudioBeatAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;

    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(widget.size, widget.size),
              painter: _CircularVisualizerPainter(
                animation: _controller,
                color: color,
                isPlaying: widget.isPlaying,
              ),
            ),
            // Central icon with a subtle pulse
            if (widget.isPlaying)
              ScaleTransition(
                scale: _controller.drive(
                  Tween<double>(begin: 1.0, end: 1.12).chain(
                    CurveTween(
                      curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
                    ),
                  ),
                ),
                child: _buildCentralIcon(color),
              )
            else
              _buildCentralIcon(color),
          ],
        ),
      ),
    );
  }

  Widget _buildCentralIcon(Color color) {
    return Container(
      padding: EdgeInsets.all(widget.size * 0.1),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.1),
      ),
      child: Icon(
        Icons.music_note,
        size: widget.size * 0.4,
        color: color,
      ),
    );
  }
}

class _CircularVisualizerPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;
  final bool isPlaying;

  _CircularVisualizerPainter({
    required this.animation,
    required this.color,
    required this.isPlaying,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;
    const barCount = 40; // Reduced from 80
    final maxBarHeight = size.width * 0.15;

    // Layer 1: Glow effect - Simplified
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.1)
      ..strokeWidth = 3.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
      ..strokeCap = StrokeCap.round;

    // Layer 2: Main bars
    final mainPaint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    if (isPlaying) {
      final cycle = animation.value * 2 * math.pi;
      final beat = math.pow(math.sin(cycle), 4).toDouble();

      for (int i = 0; i < barCount; i++) {
        final angle = (i / barCount) * 2 * math.pi;

        // High-energy rhythmic pattern - Simplified math
        final combined = (math.sin((angle * 3) + cycle * 2) + 
                         math.cos((angle * 5) - cycle * 3)) / 2.0;
        
        final barHeight = (combined.abs() * maxBarHeight * (0.3 + beat * 1.5)) + 2.0;

        final cosA = math.cos(angle);
        final sinA = math.sin(angle);

        final startOffset = Offset(
          center.dx + cosA * radius,
          center.dy + sinA * radius,
        );

        final endOffset = Offset(
          center.dx + cosA * (radius + barHeight),
          center.dy + sinA * (radius + barHeight),
        );

        canvas.drawLine(startOffset, endOffset, glowPaint);
        canvas.drawLine(startOffset, endOffset, mainPaint);
      }
    } else {
      // Static state
      for (int i = 0; i < barCount; i++) {
        final angle = (i / barCount) * 2 * math.pi;
        final startOffset = Offset(
          center.dx + math.cos(angle) * radius,
          center.dy + math.sin(angle) * radius,
        );
        final endOffset = Offset(
          center.dx + math.cos(angle) * (radius + 2.0),
          center.dy + math.sin(angle) * (radius + 2.0),
        );
        canvas.drawLine(startOffset, endOffset, mainPaint);
      }
    }

    // Inner detail
    canvas.drawCircle(
      center, 
      radius, 
      Paint()
        ..color = color.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
    );
  }

  @override
  bool shouldRepaint(_CircularVisualizerPainter oldDelegate) => isPlaying;
}
