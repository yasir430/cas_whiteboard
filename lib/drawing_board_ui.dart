import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'package:drawing_board/drawing_painter.dart';
import 'package:drawing_board/shape.dart';
import 'package:drawing_board/stroke.dart';
import 'package:drawing_board/toolbar.dart';

enum PainterColors { black, red, blue, amber, green }
enum PainterStroke { decremnt, small, medium, large, increment }
enum Tool { pen, eraser, shape, hand }
enum ShapeType { line, circle, rectangle, arrow }

class DrawingBoardUI extends StatefulWidget {
  const DrawingBoardUI({super.key});

  @override
  State<DrawingBoardUI> createState() => _DrawingBoardUIState();
}

class _DrawingBoardUIState extends State<DrawingBoardUI> {
  List<Stroke> strokes = [];
  List<dynamic> history = [];
  List<dynamic> redoStack = [];
  List<Shape> shapes = [];
  Shape? currentShape;
  
  Color paintColor = Colors.black;
  double paintStroke = 3.0;
  PainterColors selectedColor = PainterColors.black;
  PainterStroke selectedStroke = PainterStroke.small;
  Tool selectedTool = Tool.pen;
  ShapeType selectShape = ShapeType.line;

  // CRITICAL FIX: A counter that increments on every touch to force real-time updates
  int _renderCounter = 0;

  Matrix4 _transformationMatrix = Matrix4.identity();

  Offset _screenToCanvasSpace(Offset screenPosition) {
    final Matrix4 invertedMatrix = Matrix4.inverted(_transformationMatrix);
    return MatrixUtils.transformPoint(invertedMatrix, screenPosition);
  }

  void _painterStroke(PainterStroke stroke) {
    setState(() {
      selectedStroke = stroke;
      switch (stroke) {
        case PainterStroke.small: paintStroke = 3.0; break;
        case PainterStroke.medium: paintStroke = 5.0; break;
        case PainterStroke.large: paintStroke = 7.0; break;
        case PainterStroke.increment: paintStroke++; break;
        case PainterStroke.decremnt: paintStroke--; break;
      }
    });
  }

  void _painterColor(PainterColors color) {
    setState(() {
      selectedColor = color;
      switch (color) {
        case PainterColors.black: paintColor = Colors.black; break;
        case PainterColors.red: paintColor = Colors.red; break;
        case PainterColors.blue: paintColor = Colors.blue; break;
        case PainterColors.green: paintColor = Colors.green; break;
        case PainterColors.amber: paintColor = Colors.amber; break;
      }
    });
  }

  void _clearCanvas() {
    setState(() {
      strokes.clear();
      shapes.clear();
      _renderCounter++;
    });
  }

  void _undoStroke() {
    setState(() {
      if (history.isEmpty) return;
      final item = history.removeLast();
      redoStack.add(item);
      if (item is Stroke) strokes.remove(item);
      else if (item is Shape) shapes.remove(item);
      _renderCounter++;
    });
  }

  void _redoStroke() {
    setState(() {
      if (redoStack.isEmpty) return;
      final item = redoStack.removeLast();
      history.add(item);
      if (item is Stroke) strokes.add(item);
      else if (item is Shape) shapes.add(item);
      _renderCounter++;
    });
  }

  void _selectPen() { setState(() => selectedTool = Tool.pen); }
  void _selectEraser() { setState(() => selectedTool = Tool.eraser); }
  void _selectHand() { setState(() => selectedTool = Tool.hand); }
  void _selectShape(ShapeType shape) {
    setState(() {
      selectShape = shape;
      selectedTool = Tool.shape;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Size(:width, :height) = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.2,
        shadowColor: Colors.black,
        leading: const Icon(Icons.menu_rounded, color: Colors.black, size: 30),
        title: const Text('WhiteBoard', style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.w500)),
        actions: [
          Container(
            height: 40, width: 100,
            decoration: BoxDecoration(color: const Color.fromARGB(255, 47, 107, 249), borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                const Spacer(flex: 10),
                Expanded(flex: 25, child: SvgPicture.asset('icons/save.svg', height: height * 0.030, colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn))),
                const Spacer(flex: 8),
                const Expanded(flex: 47, child: Text('Save', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w500))),
                const Spacer(flex: 10),
              ],
            ),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: Center(
        child: Stack(
          children: [
            Listener(
              onPointerSignal: (pointerSignal) {
                if (pointerSignal is PointerScrollEvent) {
                  setState(() {
                    double zoomFactor = pointerSignal.scrollDelta.dy > 0 ? 0.9 : 1.1;
                    Offset localPointer = pointerSignal.localPosition;
                    Offset canvasPointer = _screenToCanvasSpace(localPointer);

                    _transformationMatrix = _transformationMatrix.clone()
                      ..translate(canvasPointer.dx, canvasPointer.dy)
                      ..scale(zoomFactor)
                      ..translate(-canvasPointer.dx, -canvasPointer.dy);
                    
                    _renderCounter++; // Update view cache boundary on scroll
                  });
                }
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) {
                  if (selectedTool == Tool.hand) return;

                  final canvasPos = _screenToCanvasSpace(details.localPosition);

                  if (selectedTool == Tool.pen || selectedTool == Tool.eraser) {
                    final stroke = Stroke(
                      points: [canvasPos],
                      color: selectedTool == Tool.eraser ? Colors.white : paintColor,
                      stroke: selectedTool == Tool.eraser ? 30.0 : paintStroke,
                    );
                    history.add(stroke);
                    strokes.add(stroke);
                    redoStack.clear();
                  } else if (selectedTool == Tool.shape) {
                    currentShape = Shape(
                      color: paintColor,
                      start: canvasPos,
                      end: canvasPos,
                      strokeWidth: paintStroke,
                      type: selectShape,
                    );
                  }
                  _renderCounter++;
                  setState(() {});
                },
                onPanUpdate: (details) {
                  if (selectedTool == Tool.hand) {
                    setState(() {
                      _transformationMatrix = _transformationMatrix.clone()
                        ..translate(details.delta.dx, details.delta.dy);
                      _renderCounter++;
                    });
                    return;
                  }

                  final canvasPos = _screenToCanvasSpace(details.localPosition);

                  if (selectedTool == Tool.pen || selectedTool == Tool.eraser) {
                    if (strokes.isNotEmpty) {
                      strokes.last.points.add(canvasPos);
                    }
                  } else if (selectedTool == Tool.shape && currentShape != null) {
                    currentShape!.end = canvasPos;
                  }
                  
                  _renderCounter++; // Force a new draw frame on every mouse tick
                  setState(() {});
                },
                onPanEnd: (details) {
                  if (selectedTool == Tool.hand) return;
                  if (selectedTool == Tool.shape && currentShape != null) {
                    shapes.add(currentShape!);
                    history.add(currentShape!);
                    redoStack.clear();
                    currentShape = null;
                  }
                  _renderCounter++;
                  setState(() {});
                },
                child: SizedBox.expand(
                  child: ClipRect(
                    child: Transform(
                      transform: _transformationMatrix,
                      child: CustomPaint(
                        // FIXED: Passing ValueKey forces Flutter to flush visual caches instantly
                        key: ValueKey('canvas_frame_$_renderCounter'),
                        size: const Size(10000, 10000),
                        painter: DrawingPainter(
                          strokes: strokes,
                          shapes: shapes,
                          currentShape: currentShape,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Toolbar(
              width: width, height: height,
              onColorTap: _painterColor, selectedColor: selectedColor,
              onStrokeTap: _painterStroke, selectedStroke: selectedStroke,
              onClear: _clearCanvas, onUndo: _undoStroke, onRedo: _redoStroke,
              onPenTap: _selectPen, onEraserTap: _selectEraser,
              tool: selectedTool, onShapeSelected: _selectShape, onHandTap: _selectHand,
            ),
          ],
        ),
      ),
    );
  }
}