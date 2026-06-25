import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:flutter_svg/svg.dart';

import 'package:drawing_board/drawing_painter.dart';
import 'package:drawing_board/shape.dart';
import 'package:drawing_board/stroke.dart';
import 'package:drawing_board/toolbar.dart';

enum PainterColors { black, red, blue, amber, green, gradient }
enum PainterStroke { decremnt, small, medium, large, increment }
enum Tool { pen, eraser, shape, hand }
enum ShapeType { line, circle, rectangle, arrow }

class UndoIntent extends Intent {
  const UndoIntent();
}

class RedoIntent extends Intent {
  const RedoIntent();
}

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
  double eraserStroke = 20.0; 
  
  PainterColors selectedColor = PainterColors.black;
  PainterStroke selectedStroke = PainterStroke.small;
  Tool selectedTool = Tool.pen;
  ShapeType selectShape = ShapeType.line;

  int _renderCounter = 0;
  Matrix4 _transformationMatrix = Matrix4.identity();
  bool _isDrawing = false;

  final FocusNode _boardFocusNode = FocusNode();

  @override
  void dispose() {
    _boardFocusNode.dispose();
    super.dispose();
  }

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
        // --- ADDED: Use Colors.transparent as a signature fallback for gradients ---
        case PainterColors.gradient: paintColor = Colors.transparent; break; 
      }
    });
  }

  void _clearCanvas() {
    setState(() {
      history.clear();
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
  
  void _selectEraser(double size) { 
    setState(() {
      selectedTool = Tool.eraser;
      eraserStroke = size;
    }); 
  }
  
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_boardFocusNode.hasFocus) {
        _boardFocusNode.requestFocus();
      }
    });

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyZ): const UndoIntent(),
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyY): const RedoIntent(),
        LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyZ): const UndoIntent(),
        LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyY): const RedoIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          UndoIntent: CallbackAction<UndoIntent>(onInvoke: (intent) => _undoStroke()),
          RedoIntent: CallbackAction<RedoIntent>(onInvoke: (intent) => _redoStroke()),
        },
        child: Focus(
          focusNode: _boardFocusNode,
          autofocus: true,
          child: Scaffold(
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
                    onPointerDown: (PointerDownEvent event) {
                      if (!_boardFocusNode.hasFocus) _boardFocusNode.requestFocus();

                      if (event.buttons == kSecondaryButton || selectedTool == Tool.hand) {
                        _isDrawing = false;
                        return; 
                      }

                      _isDrawing = true;
                      final canvasPos = _screenToCanvasSpace(event.localPosition);

                      if (selectedTool == Tool.pen || selectedTool == Tool.eraser) {
                        final stroke = Stroke(
                          points: [canvasPos],
                          color: selectedTool == Tool.eraser ? Colors.white : paintColor,
                          stroke: selectedTool == Tool.eraser ? eraserStroke : paintStroke,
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
                      setState(() { _renderCounter++; });
                    },
                    onPointerMove: (PointerMoveEvent event) {
                      if (event.buttons == kSecondaryButton || selectedTool == Tool.hand) {
                        setState(() {
                          _transformationMatrix = _transformationMatrix.clone()
                            ..translate(event.delta.dx, event.delta.dy);
                          _renderCounter++;
                        });
                        return;
                      }

                      if (!_isDrawing) return;
                      final canvasPos = _screenToCanvasSpace(event.localPosition);

                      if (selectedTool == Tool.pen || selectedTool == Tool.eraser) {
                        if (strokes.isNotEmpty) {
                          strokes.last.points.add(canvasPos);
                        }
                      } else if (selectedTool == Tool.shape && currentShape != null) {
                        currentShape!.end = canvasPos;
                      }
                      
                      setState(() { _renderCounter++; });
                    },
                    onPointerUp: (PointerUpEvent event) {
                      if (!_isDrawing) return;
                      _isDrawing = false;

                      if (selectedTool == Tool.shape && currentShape != null) {
                        shapes.add(currentShape!);
                        history.add(currentShape!);
                        redoStack.clear();
                        currentShape = null;
                      }
                      setState(() { _renderCounter++; });
                    },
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
                          
                          _renderCounter++; 
                        });
                      }
                    },
                    child: SizedBox.expand(
                      child: ClipRect(
                        child: ExcludeSemantics(
                          child: CustomPaint(
                            key: ValueKey('canvas_frame_$_renderCounter'),
                            size: Size.infinite, 
                            painter: DrawingPainter(
                              history: history,
                              currentShape: currentShape,
                              transformationMatrix: _transformationMatrix,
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
                    onPenTap: _selectPen, 
                    onEraserTap: _selectEraser, 
                    tool: selectedTool, onShapeSelected: _selectShape, onHandTap: _selectHand,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}