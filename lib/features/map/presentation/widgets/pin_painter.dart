import 'package:flutter/material.dart';

// Épingle en goutte : pointe en bas au centre, ombre portée au sol.
class PinPainter extends CustomPainter {
  const PinPainter({
    required this.fill,
    required this.outline,
    required this.outlineWidth,
    required this.shadow,
  });

  static const shadowHeight = 6.0;

  final Color fill;
  final Color outline;
  final double outlineWidth;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = outlineWidth / 2;
    final radius = size.width / 2 - inset;
    final tip = Offset(size.width / 2, size.height - shadowHeight / 2);
    final center = Offset(size.width / 2, radius + inset);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..quadraticBezierTo(
        center.dx - radius,
        center.dy + radius * 0.9,
        center.dx - radius,
        center.dy,
      )
      ..arcToPoint(
        Offset(center.dx + radius, center.dy),
        radius: Radius.circular(radius),
      )
      ..quadraticBezierTo(
        center.dx + radius,
        center.dy + radius * 0.9,
        tip.dx,
        tip.dy,
      )
      ..close();
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: tip,
          width: size.width * 0.4,
          height: shadowHeight,
        ),
        Paint()..color = shadow,
      )
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = outlineWidth
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(PinPainter oldDelegate) =>
      oldDelegate.fill != fill ||
      oldDelegate.outline != outline ||
      oldDelegate.outlineWidth != outlineWidth ||
      oldDelegate.shadow != shadow;
}
