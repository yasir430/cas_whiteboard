import 'package:drawing_board/colors_data.dart';
import 'package:drawing_board/drawing_board_ui.dart';
import 'package:drawing_board/strok_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

typedef SelectedShape = void Function(ShapeType);

class Toolbar extends StatefulWidget {
  const Toolbar({
    super.key,
    required this.height,
    required this.width,
    required this.onColorTap,
    required this.selectedColor,
    required this.onStrokeTap,
    required this.selectedStroke,
    required this.onClear,
    required this.onUndo,
    required this.onRedo,
    required this.onEraserTap, // Changed to support sizing values
    required this.onPenTap,
    required this.tool,
    required this.onShapeSelected,
    required this.onHandTap,
    required this.onGalleryTap,
    this.opacity = 0.0,
  });

  final double height;
  final double width;

  final PainterColors selectedColor;
  final OnColorTap onColorTap;
  final OnStrokeTap onStrokeTap;
  final PainterStroke selectedStroke;
  final VoidCallback onClear;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final ValueChanged<double> onEraserTap; // Updated Type here
  final VoidCallback onPenTap;
  final VoidCallback onHandTap;
  final VoidCallback onGalleryTap;
  final Tool tool;
  final SelectedShape onShapeSelected;
  final double opacity;

  @override
  State<Toolbar> createState() => _ToolbarState();
}

class _ToolbarState extends State<Toolbar> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Spacer(flex: 90),
          Expanded(
            flex: 10,
            child: Padding(
              padding: EdgeInsets.only(
                // Simplified from EdgeInsetsGeometry.only
                bottom: 15,
                left: 280,
                right: 280,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 25,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Spacer(flex: 50),
                    Expanded(
                      flex: 100,
                      child: GestureDetector(
                        onTap: widget.onGalleryTap,
                        behavior: HitTestBehavior.opaque,
                        child: Tooltip(
                          message: 'Template Images',
                          child: SvgPicture.asset(
                            height: double.infinity,
                            'icons/gallery2.svg',
                          ),
                        ),
                      ),
                    ),
                    Spacer(flex: 40),
                    Expanded(flex: 3, child: Line(height: widget.height)),
                    Spacer(flex: 40),
                    Expanded(
                      flex: 120,
                      child: GestureDetector(
                        onTap: widget.onPenTap,
                        child: IconContainer(
                          opacity: widget.tool == Tool.pen ? 0.2 : 0.0,
                          height: widget.height,
                          icon: 'icons/editt.svg',
                        ),
                      ),
                    ),
                    Spacer(flex: 10),

                    // --- MODIFIED ERASER WIDGET ---
                    Expanded(
                      flex: 120,
                      child: PopupMenuButton<double>(
                        color: Colors.white,
                        tooltip: 'Eraser Sizes',
                        onSelected: widget.onEraserTap,
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 10.0,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 10,
                                  color: Colors.black54,
                                ),
                                SizedBox(width: 12),
                                Text('Small Eraser'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 20.0,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 16,
                                  color: Colors.black54,
                                ),
                                SizedBox(width: 12),
                                Text('Medium Eraser'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 40.0,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 24,
                                  color: Colors.black54,
                                ),
                                SizedBox(width: 12),
                                Text('Large Eraser'),
                              ],
                            ),
                          ),
                        ],
                        child: IconContainer(
                          opacity: widget.tool == Tool.eraser ? 0.2 : 0.0,
                          height: widget.height,
                          icon: 'icons/eraser.svg',
                        ),
                      ),
                    ),

                    // --------------------------------
                    Spacer(flex: 30),
                    Expanded(flex: 3, child: Line(height: widget.height)),
                    Spacer(flex: 30),
                    Expanded(
                      flex: 727,
                      child: ColorsData(
                        selectedColor: widget.selectedColor,
                        onColorTap: widget.onColorTap,
                        height: widget.height,
                        width: widget.width,
                      ),
                    ),
                    Spacer(flex: 30),
                    Expanded(flex: 3, child: Line(height: widget.height)),
                    Spacer(flex: 10),
                    Expanded(
                      flex: 679,
                      child: StrokeData(
                        onStrokeTap: widget.onStrokeTap,
                        selectedStroke: widget.selectedStroke,
                        height: widget.height,
                        width: widget.width,
                      ),
                    ),
                    Spacer(flex: 10),
                    Expanded(flex: 3, child: Line(height: widget.height)),
                    Spacer(flex: 30),
                    Expanded(
                      flex: 120,
                      child: GestureDetector(
                        onTap: widget.onHandTap,
                        child: IconContainer(
                          height: widget.height,
                          opacity: widget.opacity,
                          icon: 'icons/hand.svg',
                        ),
                      ),
                    ),
                    Spacer(flex: 20),
                    Expanded(
                      flex: 120,
                      child: IconContainer(
                        height: widget.height,
                        icon: 'icons/table.svg',
                      ),
                    ),
                    Expanded(
                      flex: 120,
                      child: PopupMenuButton<ShapeType>(
                        color: Colors.white,
                        tooltip: 'Shapes',
                        onSelected: widget.onShapeSelected,
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: ShapeType.line,
                            child: Row(
                              children: [
                                Icon(Icons.horizontal_rule),
                                SizedBox(width: 8),
                                Text('Line'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: ShapeType.rectangle,
                            child: Row(
                              children: [
                                Icon(Icons.rectangle_outlined),
                                SizedBox(width: 8),
                                Text('Rectangle'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: ShapeType.circle,
                            child: Row(
                              children: [
                                Icon(Icons.circle_outlined),
                                SizedBox(width: 8),
                                Text('Circle'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: ShapeType.arrow,
                            child: Row(
                              children: [
                                Icon(Icons.arrow_right_alt),
                                SizedBox(width: 8),
                                Text('Arrow'),
                              ],
                            ),
                          ),
                        ],
                        child: IconContainer(
                          height: widget.height,
                          icon: 'icons/shapes.svg',
                        ),
                      ),
                    ),
                    Spacer(flex: 20),
                    Expanded(flex: 3, child: Line(height: widget.height)),
                    Spacer(flex: 20),
                    Expanded(
                      flex: 120,
                      child: GestureDetector(
                        onTap: widget.onUndo,
                        child: IconTextContainer(
                          icon: Icons.undo_rounded,
                          text: 'Undo',
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 120,
                      child: GestureDetector(
                        onTap: widget.onRedo,
                        child: IconTextContainer(
                          icon: Icons.redo_rounded,
                          text: 'Redo',
                        ),
                      ),
                    ),
                    Spacer(flex: 10),
                    Expanded(
                      flex: 120,
                      child: GestureDetector(
                        onTap: widget.onClear,
                        child: Column(
                          children: [
                            Spacer(flex: 10),
                            Expanded(
                              flex: 50,
                              child: SvgPicture.asset(
                                'icons/delete.svg',
                                colorFilter: ColorFilter.mode(
                                  Colors.red,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 30,
                              child: Text(
                                'Clear',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Spacer(flex: 10),
                          ],
                        ),
                      ),
                    ),
                    Spacer(flex: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Keeping your other companion layout classes intact
class IconTextContainer extends StatelessWidget {
  const IconTextContainer({
    super.key,
    required this.icon,
    required this.text,
    this.iconColor = Colors.black,
  });
  final IconData icon;
  final String text;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Spacer(flex: 15),
        Expanded(flex: 45, child: Icon(icon, color: iconColor)),
        Expanded(
          flex: 30,
          child: Text(
            text,
            style: TextStyle(
              color: Colors.black.withValues(alpha: 0.9),
              fontSize: 11,
            ),
          ),
        ),
        Spacer(flex: 10),
      ],
    );
  }
}

class IconContainer extends StatelessWidget {
  const IconContainer({
    super.key,
    required this.height,
    required this.icon,
    this.opacity = 0.0,
  });
  final double height;
  final double opacity;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height * 0.054,
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Center(
        child: SvgPicture.asset(
          height: height * 0.033,
          icon,
          colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn),
        ),
      ),
    );
  }
}

class Line extends StatelessWidget {
  const Line({super.key, required this.height});
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height * 0.045,
      decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.5)),
    );
  }
}
