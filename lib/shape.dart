import 'package:drawing_board/drawing_board_ui.dart';
import 'package:flutter/animation.dart';

class Shape {
  ShapeType type;
  Offset start;
  Offset end;
  Color color;
  double strokeWidth;

  Shape({
    required this.color,
    required this.end,
    required this.start,
    required this.strokeWidth,
    required this.type,
  });
}
