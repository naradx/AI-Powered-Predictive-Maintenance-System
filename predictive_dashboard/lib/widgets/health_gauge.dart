import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Signature widget: a 270° instrument-panel style dial for the machine's
/// overall health score, with tick marks and a soft glow that matches the
/// current health color (teal / amber / red).
class HealthGauge extends StatelessWidget {
  final double health;
  final Color color;

  const HealthGauge({
    super.key,
    required this.health,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(
          begin: 0,
          end: health.clamp(0, 100).toDouble(),
        ),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) {
          return CustomPaint(
            painter: _HealthGaugePainter(
              value: animatedValue,
              color: color,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.precision_manufacturing,
                    color: Colors.white.withOpacity(0.08),
                    size: 30,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${animatedValue.toStringAsFixed(0)}%",
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: color,
                      shadows: [
                        Shadow(color: color.withOpacity(0.5), blurRadius: 18),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "MACHINE HEALTH",
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 2,
                      color: Colors.white38,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HealthGaugePainter extends CustomPainter {
  final double value;
  final Color color;

  _HealthGaugePainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 14;

    const startAngle = math.pi * 0.75; // 135°
    const sweepAngle = math.pi * 1.5; // 270° total sweep

    // Background track
    final trackPaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // Progress arc
    final progressSweep = sweepAngle * (value.clamp(0, 100) / 100);

    if (progressSweep > 0) {
      final progressPaint = Paint()
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + sweepAngle,
          colors: [color.withOpacity(0.35), color],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        progressSweep,
        false,
        progressPaint,
      );
    }

    // Tick marks every 10%
    final tickPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 2;

    for (int i = 0; i <= 10; i++) {
      final angle = startAngle + sweepAngle * (i / 10);
      final outer = Offset(
        center.dx + (radius + 10) * math.cos(angle),
        center.dy + (radius + 10) * math.sin(angle),
      );
      final inner = Offset(
        center.dx + (radius + 2) * math.cos(angle),
        center.dy + (radius + 2) * math.sin(angle),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HealthGaugePainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.color != color;
  }
}
