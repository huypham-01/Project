import 'package:flutter/material.dart';
import 'dart:math' as math;

class DonutPainter extends CustomPainter {
  final List<Color> colors;
  final List<double> fractions;

  DonutPainter({required this.colors, required this.fractions});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 4;
    final innerRadius = outerRadius * 0.6;
    double startAngle = -math.pi / 2;

    for (int i = 0; i < fractions.length; i++) {
      final paint = Paint()..color = colors[i]..style = PaintingStyle.fill;
      final sweepAngle = fractions[i] * 2 * math.pi;
      final endAngle = startAngle + sweepAngle;
      final outerStart = center + Offset(outerRadius * math.cos(startAngle), outerRadius * math.sin(startAngle));
      final innerEnd = center + Offset(innerRadius * math.cos(endAngle), innerRadius * math.sin(endAngle));
      final path = Path()
        ..moveTo(outerStart.dx, outerStart.dy)
        ..arcTo(Rect.fromCircle(center: center, radius: outerRadius), startAngle, sweepAngle, false)
        ..lineTo(innerEnd.dx, innerEnd.dy)
        ..arcTo(Rect.fromCircle(center: center, radius: innerRadius), endAngle, -sweepAngle, false)
        ..lineTo(outerStart.dx, outerStart.dy)
        ..close();
      canvas.drawPath(path, paint);
      startAngle = endAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}