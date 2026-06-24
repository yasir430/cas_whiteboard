import 'package:drawing_board/drawing_board_ui.dart';
import 'package:flutter/material.dart';

typedef OnStrokeTap = void Function(PainterStroke);

class StrokeData extends StatelessWidget {
  const StrokeData({
    super.key,
    required this.height,
    required this.width,
    this.opacity = 0.0,
    required this.onStrokeTap,
    required this.selectedStroke,
  });
  final double height;
  final double width;
  final double opacity;
  final OnStrokeTap onStrokeTap;
  final PainterStroke selectedStroke;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Spacer(flex: 4),
        Expanded(
          flex: 16,
          child: GestureDetector(
            onTap: () => onStrokeTap(PainterStroke.decremnt),
            child: Container(
              height: height * 0.05,
              decoration: BoxDecoration(
                color: selectedStroke == PainterStroke.decremnt
                    ? Colors.blue.withValues(alpha: 0.2)
                    : Colors.blue.withValues(alpha: 0.0),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(
                child: Container(
                  width: width * 0.008,
                  height: height * 0.003,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          ),
        ),
        Spacer(flex: 3),
        Expanded(
          flex: 16,
          child: GestureDetector(
            onTap: () => onStrokeTap(PainterStroke.small),
            child: Container(
              height: height * 0.05,
              decoration: BoxDecoration(
                color: selectedStroke == PainterStroke.small
                    ? Colors.blue.withValues(alpha: 0.2)
                    : Colors.blue.withValues(alpha: 0.0),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(
                child: Container(
                  width: width * 0.0025,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ),
        Spacer(flex: 3),
        Expanded(
          flex: 16,
          child: GestureDetector(
            onTap: () => onStrokeTap(PainterStroke.medium),
            child: Container(
              height: height * 0.05,
              decoration: BoxDecoration(
                color:selectedStroke == PainterStroke.medium
                    ? Colors.blue.withValues(alpha: 0.2)
                    : Colors.blue.withValues(alpha: 0.0),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(
                child: Container(
                  width: width * 0.004,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ),
        Spacer(flex: 3),
        Expanded(
          flex: 16,
          child: GestureDetector(
            onTap: () => onStrokeTap(PainterStroke.large),
            child: Container(
              height: height * 0.05,
              decoration: BoxDecoration(
                color: selectedStroke == PainterStroke.large
                    ? Colors.blue.withValues(alpha: 0.2)
                    : Colors.blue.withValues(alpha: 0.0),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(
                child: Container(
                  width: width * 0.006,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ),
        Spacer(flex: 3),
        Expanded(
          flex: 16,
          child: GestureDetector(
            onTap: () => onStrokeTap(PainterStroke.increment),
            child: Container(
              height: height * 0.05,
              decoration: BoxDecoration(
                color:selectedStroke == PainterStroke.increment
                    ? Colors.blue.withValues(alpha: 0.2)
                    : Colors.blue.withValues(alpha: 0.0),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(
                child: Icon(Icons.add_rounded, color: Colors.black),
              ),
            ),
          ),
        ),
        Spacer(flex: 4),
      ],
    );
  }
}
