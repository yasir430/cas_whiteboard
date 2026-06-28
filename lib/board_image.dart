import 'dart:ui';
import 'dart:ui' as ui;

// or use basic material framework types

class BoardImage {
  final ui.Image image;
  Offset position;
  double width;
  double height;

  BoardImage({
    required this.image,
    required this.position,
    this.width = 150.0,
    this.height = 150.0,
  });

  Rect get bounds => Rect.fromLTWH(position.dx, position.dy, width, height);

  Rect get resizeHandleBounds {
    const double handleSize = 25.0;
    return Rect.fromLTWH(
      position.dx + width - (handleSize / 2),
      position.dy + height - (handleSize / 2),
      handleSize,
      handleSize,
    );
  }
}