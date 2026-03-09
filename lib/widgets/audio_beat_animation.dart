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
      duration: const Duration(milliseconds: 3000),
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

    return SizedBox(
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
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              double scale = 1.0;
              if (widget.isPlaying) {
                scale =
                    1.0 + (math.sin(_controller.value * 4 * math.pi) * 0.05);
              }

              return Transform.scale(
                scale: scale,
                child: Container(
                  padding: EdgeInsets.all(widget.size * 0.1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.1),
                  ),
                  child: Icon(
                    Icons.music_note_rounded,
                    size: widget.size * 0.4,
                    color: color,
                  ),
                ),
              );
            },
          ),
        ],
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
    final radius = size.width / 2.8;
    final barCount = 64; 
    final maxBarHeight = size.width / 8;

    // Layer 1: Glow effect
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..strokeWidth = 4.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
      ..strokeCap = StrokeCap.round;

    // Layer 2: Main bars
    final mainPaint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < barCount; i++) {
      final angle = (i / barCount) * 2 * math.pi;

      double barHeight = 2.0;

      if (isPlaying) {
        double wave1 = math.sin((angle * 2) + (animation.value * 2 * math.pi));
        double wave2 = math.cos((angle * 5) - (animation.value * 4 * math.pi));
        double wave3 = math.sin((angle * 3) + (animation.value * 1.5 * math.pi));
        double combined = (wave1 + wave2 + wave3) / 3.0;
        barHeight = (combined.abs() * maxBarHeight) + 2.0;
      }

      final startOffset = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );

      final endOffset = Offset(
        center.dx + math.cos(angle) * (radius + barHeight),
        center.dy + math.sin(angle) * (radius + barHeight),
      );

      // Draw glow
      canvas.drawLine(startOffset, endOffset, glowPaint);
      // Draw main bar
      canvas.drawLine(startOffset, endOffset, mainPaint);
    }

    // Inner secondary bars for complexity
    final innerPaint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < barCount / 2; i++) {
      final angle = (i / (barCount / 2)) * 2 * math.pi;
      double innerHeight = 2.0;

      if (isPlaying) {
        double wave = math.sin((angle * 4) - (animation.value * 3 * math.pi));
        innerHeight = (wave.abs() * (maxBarHeight / 2)) + 2.0;
      }

      final startOffset = Offset(
        center.dx + math.cos(angle) * (radius - 5),
        center.dy + math.sin(angle) * (radius - 5),
      );

      final endOffset = Offset(
        center.dx + math.cos(angle) * (radius - 5 - innerHeight),
        center.dy + math.sin(angle) * (radius - 5 - innerHeight),
      );

      canvas.drawLine(startOffset, endOffset, innerPaint);
    }

    final circlePaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius, circlePaint);
  }

  @override
  bool shouldRepaint(_CircularVisualizerPainter oldDelegate) => isPlaying;
}
