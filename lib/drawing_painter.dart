import 'dart:math' as math;
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drawing_board/board_image.dart';
import 'package:drawing_board/drawing_board_ui.dart';
import 'package:drawing_board/shape.dart';
import 'package:drawing_board/stroke.dart';
import 'package:flutter/material.dart';

// FIX: A custom transform wrapper that updates the gradient based on canvas movement
class CanvasTransform extends GradientTransform {
  final Matrix4 transformMatrix;
  const CanvasTransform(this.transformMatrix);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    // This maps the gradient space directly with the canvas viewport coordinates
    return transformMatrix;
  }
}

class DrawingPainter extends CustomPainter {
  final List<dynamic> history;
  final Shape? currentShape;
  final Matrix4 transformationMatrix;
  final BoardImage? selectedImage; 

  DrawingPainter({
    super.repaint,
    required this.history,
    this.currentShape,
    required this.transformationMatrix,
    this.selectedImage, 
  });

  @override
  void paint(Canvas canvas, Size size) {
    // --- CORRECT PROFESSIONAL ERASER LOGIC ---
    final Rect bounds = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.saveLayer(bounds, Paint());
    
    canvas.transform(transformationMatrix.storage);

    // FIX: Attach the canvas matrix transform directly into the LinearGradient configuration
    final Gradient drawingGradient = LinearGradient(
      colors: const [
        Colors.purple, Colors.orange, Colors.blue, Colors.teal, Colors.amber,
        Colors.purple, Colors.orange, Colors.blue, Colors.teal, Colors.amber,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      transform: CanvasTransform(Matrix4.inverted(transformationMatrix)),
    );

    for (final item in history) {
      if (item is Stroke) {
        final paint = Paint()
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke
          ..strokeWidth = item.stroke;

        if (item.color == Colors.transparent && item.stroke >= 20.0) {
          paint.blendMode = BlendMode.clear;
          paint.color = const Color(0x00000000); 
        } else if (item.color == Colors.transparent) {
          paint.shader = drawingGradient.createShader(bounds);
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

        _drawShape(canvas, item, paint, bounds, drawingGradient);
      } 
      else if (item is BoardImage) {
        final Rect srcRect = Rect.fromLTWH(0, 0, item.image.width.toDouble(), item.image.height.toDouble());
        final Rect dstRect = Rect.fromLTWH(item.position.dx, item.position.dy, item.width, item.height);

        canvas.drawImageRect(item.image, srcRect, dstRect, Paint());

        if (item == selectedImage) {
          final borderPaint = Paint()
            ..color = Colors.blue
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0;
          
          canvas.drawRect(dstRect, borderPaint);

          final handlePaint = Paint()
            ..color = Colors.blue
            ..style = PaintingStyle.fill;
          
          canvas.drawCircle(
            Offset(item.position.dx + item.width, item.position.dy + item.height),
            8.0, 
            handlePaint,
          );
        }
      }
    }

    if (currentShape != null) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      _drawShape(canvas, currentShape!, paint, bounds, drawingGradient);
    }

    canvas.restore(); 
  }

  void _drawShape(Canvas canvas, Shape shape, Paint paint, Rect bounds, Gradient drawingGradient) {
    paint.strokeWidth = shape.strokeWidth;
    if (shape.color == Colors.transparent) {
      paint.shader = drawingGradient.createShader(bounds);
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
        
        final double angle = atan2(shape.end.dy - shape.start.dy, shape.end.dx - shape.start.dx);
        final double headSize = max(shape.strokeWidth * 4, 15.0); 
        const double arrowAngle = pi / 6; 

        final Offset p1 = Offset(
          shape.end.dx - headSize * cos(angle - arrowAngle),
          shape.end.dy - headSize * sin(angle - arrowAngle),
        );
        final Offset p2 = Offset(
          shape.end.dx - headSize * cos(angle + arrowAngle),
          shape.end.dy - headSize * sin(angle + arrowAngle), 
        );

        final Path path = Path()
          ..moveTo(p1.dx, p1.dy)
          ..lineTo(shape.end.dx, shape.end.dy)
          ..lineTo(p2.dx, p2.dy);
          
        canvas.drawPath(path, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) {
    return oldDelegate.history != history ||
        oldDelegate.currentShape != currentShape ||
        oldDelegate.transformationMatrix != transformationMatrix ||
        oldDelegate.selectedImage != selectedImage; 
  }
}