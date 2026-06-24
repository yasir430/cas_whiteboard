import 'dart:math' as math;
import 'dart:math';

import 'package:drawing_board/drawing_board_ui.dart';
import 'package:drawing_board/shape.dart';
import 'package:drawing_board/stroke.dart';
import 'package:flutter/material.dart';

class DrawingPainter extends CustomPainter {
  final List<Stroke> strokes;
  final List<Shape> shapes;
  final Shape? currentShape;

  DrawingPainter({
    super.repaint,
    required this.strokes,
    required this.shapes,
    this.currentShape,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke.stroke;

      for (int i = 0; i < stroke.points.length - 1; i++) {
        canvas.drawLine(stroke.points[i], stroke.points[i + 1], paint);
      }
    }

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final shape in shapes) {
      _drawShape(canvas, shape, paint);
    }

    if (currentShape != null) {
      _drawShape(canvas, currentShape!, paint);
    }
  }

  void _drawShape(Canvas canvas, Shape shape, Paint paint) {
    paint.color = shape.color;
    paint.strokeWidth = shape.strokeWidth;

    switch (shape.type) {
      case ShapeType.line:
        canvas.drawLine(shape.start, shape.end, paint);
        break;

      case ShapeType.rectangle:
        canvas.drawRect(Rect.fromPoints(shape.start, shape.end), paint);
        break;

      case ShapeType.circle:
        canvas.drawOval(Rect.fromPoints(shape.start, shape.end), paint);
        break;

      case ShapeType.arrow:
        canvas.drawLine(shape.start, shape.end, paint);

        final angle = atan2(
          shape.end.dy - shape.start.dy,
          shape.end.dx - shape.start.dx,
        );
        double headSize = shape.strokeWidth * 5;
        final p1 = Offset(
          shape.end.dx - headSize * cos(angle - pi / 7),
          shape.end.dy - headSize * sin(angle - pi / 7),
        );
        final p2 = Offset(
          shape.end.dx - headSize * math.cos(angle + pi / 7),
          shape.end.dy - headSize * math.sin(angle + pi / 7),
        );

        final path = Path();
        path.moveTo(shape.end.dx, shape.end.dy);
        path.lineTo(p1.dx, p1.dy);
        path.moveTo(shape.end.dx, shape.end.dy);
        path.lineTo(p2.dx, p2.dy);

        canvas.drawPath(path, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.shapes != shapes ||
        oldDelegate.currentShape != currentShape;
  }
}
