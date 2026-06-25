import 'package:drawing_board/drawing_board_ui.dart';
import 'package:flutter/material.dart';
typedef OnColorTap = void Function(PainterColors);
class ColorsData extends StatelessWidget {
  const ColorsData({super.key, required this.height, required this.width,   required this.selectedColor, required this.onColorTap});
  final double height;
  final double width;
 
  final PainterColors selectedColor;
  final OnColorTap onColorTap;
  
  
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Spacer(flex: 8),
        Expanded(
          flex: 174,
          child: ColorContainer(
            painterColors: PainterColors.black,
            isSelected: selectedColor == PainterColors.black,
           
            onTap: onColorTap,
            height: height,
            width: width,
            color: Colors.black,
          ),
        ),
        Spacer(flex: 22),
        Expanded(
          flex: 174,
          child: ColorContainer(
            painterColors: .red,
            isSelected: selectedColor == PainterColors.red,
           
            onTap: onColorTap,
            height: height,
            width: width,
            color: Colors.red,
          ),
        ),
        Spacer(flex: 22),
        Expanded(
          flex: 174,
          child: ColorContainer(
            painterColors: .blue,
            isSelected: selectedColor == PainterColors.blue,
           
            onTap: onColorTap,
            height: height,
            width: width,
            color: Colors.blue,
          ),
        ),
        Spacer(flex: 22),
        Expanded(
          flex: 174,
          child: ColorContainer(
            painterColors: PainterColors.green,
            isSelected: selectedColor == PainterColors.green,
            
            onTap: onColorTap,
            height: height,
            width: width,
            color: Colors.green,
          ),
        ),
        Spacer(flex: 22),
        Expanded(
          flex: 174,
          child: ColorContainer(
            painterColors: PainterColors.amber,
            isSelected: selectedColor == PainterColors.amber,
           
            onTap: onColorTap,
            height: height,
            width: width,
            color: Colors.amber,
          ),
        ),
        Spacer(flex: 22),
        Expanded(
          flex: 174,
          child: GestureDetector(
            onTap: () => onColorTap(PainterColors.gradient),
            child: Container(
              height: height * 0.05,
              decoration: BoxDecoration(
                color: selectedColor == PainterColors.gradient ? Colors.blue.withValues(alpha: 0.2) : Colors.blue.withValues(alpha: 0.0),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(
                child: Container(
                  width: width * 0.015,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white,
                        Colors.black,
                        Colors.red,
                        Colors.blue,
                        Colors.green,
                        Colors.amber,
                      ],
                      stops: [0.15, 0.3, 0.45, 0.6, 0.75, 0.9],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Spacer(flex: 8),
      ],
    );
  }
}

class ColorContainer extends StatelessWidget {
  const ColorContainer({
    super.key,
    required this.height,
    required this.width,
    required this.color,
   required this.onTap,
    required this.isSelected, required this.painterColors
  });
  final double height;
  final double width;
  final Color color;
  
  final bool isSelected;
  final OnColorTap onTap;
  final PainterColors painterColors;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(painterColors),
      child: Container(
        height: height * 0.05,
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withValues(alpha: 0.2) : Colors.blue.withValues(alpha: 0.0),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Center(
          child: Container(
            width: width * 0.015,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        ),
      ),
    );
  }
}