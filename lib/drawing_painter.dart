import 'dart:math' as math;
import 'dart:math';

import 'package:drawing_board/drawing_board_ui.dart';
import 'package:drawing_board/shape.dart';
import 'package:drawing_board/stroke.dart';
import 'package:flutter/material.dart';

class DrawingPainter extends CustomPainter {
  final List<dynamic> history;
  final Shape? currentShape;
  final Matrix4 transformationMatrix;

  // --- ADDED: Define your global drawing gradient scheme ---
  final Gradient drawingGradient = const LinearGradient(
    colors: [
      Colors.purple,
      Colors.orange,
      Colors.blue,
      Colors.teal,
      Colors.amber,
      Colors.purple,
      Colors.orange,
      Colors.blue,
      Colors.teal,
      Colors.amber,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  DrawingPainter({
    super.repaint,
    required this.history,
    this.currentShape,
    required this.transformationMatrix,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    // Manually shift and scale the canvas rendering context
    canvas.transform(transformationMatrix.storage);

    // Create a bounding box target area for the shader coordinates
    final Rect shaderBounds = Rect.fromLTWH(0, 0, size.width, size.height);

    for (final item in history) {
      if (item is Stroke) {
        final paint = Paint()
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke
          ..strokeWidth = item.stroke;

        // --- CHANGED: Check for gradient signature ---
        if (item.color == Colors.transparent) {
          paint.shader = drawingGradient.createShader(shaderBounds);
        } else {
          paint.color = item.color;
        }

        for (int i = 0; i < item.points.length - 1; i++) {
          canvas.drawLine(item.points[i], item.points[i + 1], paint);
        }
      } else if (item is Shape) {
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

        _drawShape(canvas, item, paint, shaderBounds);
      }
    }

    // Draw the active shape currently being dragged by user
    if (currentShape != null) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      _drawShape(canvas, currentShape!, paint, shaderBounds);
    }

    canvas.restore();
  }

  // --- MODIFIED: Accepts shaderBounds parameter to dynamically assign gradient shader ---
  void _drawShape(Canvas canvas, Shape shape, Paint paint, Rect shaderBounds) {
    paint.strokeWidth = shape.strokeWidth;

    // --- CHANGED: Check for gradient signature inside shape renderer ---
    if (shape.color == Colors.transparent) {
      paint.shader = drawingGradient.createShader(shaderBounds);
    } else {
      paint.color = shape.color;
    }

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
          shape.end.dy - math.sin(angle + pi / 7),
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
    return oldDelegate.history != history ||
        oldDelegate.currentShape != currentShape ||
        oldDelegate.transformationMatrix != transformationMatrix;
  }
}
