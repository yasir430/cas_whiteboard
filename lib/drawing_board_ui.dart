import 'dart:ui' as ui;
import 'dart:math' as math; // Added for math.max clamping checks
import 'package:drawing_board/board_image.dart';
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
enum Tool { pen, eraser, shape, hand, image }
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<String> galleryImages = [
    'assets/jasmine.png',
    'assets/leafss.png',
    'assets/peace.png',
    'assets/perceptron.png',
    'assets/cnn.jpg',
  ];

  List<Stroke> strokes = [];
  List<dynamic> history = [];
  List<dynamic> redoStack = [];
  List<Shape> shapes = [];
  Shape? currentShape;

  BoardImage? _selectedImage;
  Offset? _lastPointerCanvasPos;
  bool _isMovingImage = false;
  bool _isResizingImage = false;
  bool _canImageSelect = false;
  
  // NEW STATE: Tracks if the newly added image from drawer hasn't been modified yet
  bool _isFirstTimeImageResize = false; 

  Color paintColor = Colors.black;
  double paintStroke = 3.0;
  double eraserStroke = 20.0;
  double opacity = 0.0;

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
        case PainterColors.gradient: paintColor = Colors.transparent; break;
      }
    });
  }

  void _clearCanvas() {
    setState(() {
      history.clear();
      strokes.clear();
      shapes.clear();
      _selectedImage = null;
      _isFirstTimeImageResize = false;
      _renderCounter++;
    });
  }

  void _undoStroke() {
    setState(() {
      if (history.isEmpty) return;
      final item = history.removeLast();
      redoStack.add(item);
      if (item is Stroke) {
        strokes.remove(item);
      } else if (item is Shape) {
        shapes.remove(item);
      }
      if (item == _selectedImage) {
        _selectedImage = null;
        _isFirstTimeImageResize = false;
      }
      _renderCounter++;
    });
  }

  void _redoStroke() {
    setState(() {
      if (redoStack.isEmpty) return;
      final item = redoStack.removeLast();
      history.add(item);
      if (item is Stroke) {
        strokes.add(item);
      } else if (item is Shape) {
        shapes.add(item);
      }
      _renderCounter++;
    });
  }

  void _selectPen() {
    setState(() {
      selectedTool = Tool.pen;
      _selectedImage = null;
      _canImageSelect = false;
      _isFirstTimeImageResize = false;
      opacity = 0.0;
    });
  }

  void _selectEraser(double size) {
    setState(() {
      selectedTool = Tool.eraser;
      eraserStroke = size;
      _selectedImage = null;
      _canImageSelect = false;
      _isFirstTimeImageResize = false;
      opacity = 0.0;
    });
  }

  void _selectHand() {
    setState(() {
      selectedTool = Tool.hand;
      _selectedImage = null;
      _canImageSelect = true;
      _isFirstTimeImageResize = false;
      opacity = 0.2;
    });
  }

  void _selectShape(ShapeType shape) {
    setState(() {
      selectShape = shape;
      selectedTool = Tool.shape;
      _selectedImage = null;
      _canImageSelect = false;
      _isFirstTimeImageResize = false;
      opacity = 0.0;
    });
  }

  Future<void> _loadAndPlacePng(String assetPath) async {
    try {
      final ByteData data = await rootBundle.load(assetPath);
      final ui.ImmutableBuffer buffer = await ui.ImmutableBuffer.fromUint8List(
        data.buffer.asUint8List(),
      );
      final ui.ImageDescriptor descriptor = await ui.ImageDescriptor.encoded(
        buffer,
      );
      final ui.Codec codec = await descriptor.instantiateCodec();
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image decodedImage = frameInfo.image;

      final centerOffset = _screenToCanvasSpace(const Offset(250, 250));
      final newImageElement = BoardImage(
        image: decodedImage,
        position: centerOffset,
        width: 300.0,
        height: 300.0,
      );

      setState(() {
        history.add(newImageElement);
        redoStack.clear();
        _selectedImage = newImageElement;
        selectedTool = Tool.image;
        _canImageSelect = true; // Make sure touch interactions recognize image modes
        _isFirstTimeImageResize = true; // Activating immediate custom resize mode
        _renderCounter++;
      });
    } catch (e) {
      debugPrint("Error loading PNG asset: $e");
    }

    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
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
            key: _scaffoldKey,
            backgroundColor: Colors.white,
            drawer: Drawer(
              backgroundColor: Colors.white,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'Gallery Canvas Items',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: galleryImages.length,
                        itemBuilder: (context, index) {
                          final imgPath = galleryImages[index];
                          return GestureDetector(
                            onTap: () => _loadAndPlacePng(imgPath),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Image.asset(imgPath, fit: BoxFit.contain),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0.2,
              shadowColor: Colors.black,
              leading: const Icon(Icons.menu_rounded, color: Colors.black, size: 30),
              title: const Text(
                'WhiteBoard',
                style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.w500),
              ),
              actions: [
                Container(
                  height: 40,
                  width: 100,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 47, 107, 249),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Spacer(flex: 10),
                      Expanded(
                        flex: 25,
                        child: SvgPicture.asset(
                          'icons/save.svg',
                          height: height * 0.030,
                          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                        ),
                      ),
                      const Spacer(flex: 8),
                      const Expanded(
                        flex: 47,
                        child: Text(
                          'Save',
                          style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w500),
                        ),
                      ),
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

                      final canvasPos = _screenToCanvasSpace(event.localPosition);
                      _lastPointerCanvasPos = canvasPos;

                      if (_canImageSelect) {
                        // --- 1. MODIFIED FIRST TIME RESIZE BEHAVIOR ---
                        if (_isFirstTimeImageResize && _selectedImage != null) {
                          _isDrawing = false;
                          _isMovingImage = false;
                          _isResizingImage = true; // Force resize anywhere on left click drag
                          return;
                        }

                        // Standard Resize handle check
                        if (_selectedImage != null &&
                            _selectedImage!.resizeHandleBounds.contains(canvasPos)) {
                          _isDrawing = false;
                          _isMovingImage = false;
                          _isResizingImage = true;
                          return;
                        }

                        // Standard Image selection logic
                        for (var item in history.reversed) {
                          if (item is BoardImage && item.bounds.contains(canvasPos)) {
                            setState(() {
                              _selectedImage = item;
                              selectedTool = Tool.image;
                              _isDrawing = false;
                              _isMovingImage = true; 
                              _isResizingImage = false;
                              _isFirstTimeImageResize = false; // Regular image selection terminates first-time status
                            });
                            return;
                          }
                        }
                      }

                      // --- 2. RIGHT CLICK LOGIC (Image Move OR Canvas Pan) ---
                      if (event.buttons == kSecondaryButton) {
                        _isDrawing = false;
                        _isFirstTimeImageResize = false; // Any right click interaction skips first time mode
                        if (_selectedImage != null) {
                          _isMovingImage = true;
                          _isResizingImage = false;
                        } else {
                          _isMovingImage = false;
                          _isDrawing = true;
                        }
                        return;
                      }

                      _isDrawing = true;

                      if (selectedTool == Tool.pen || selectedTool == Tool.eraser) {
                        opacity = 0.0;
                        final stroke = Stroke(
                          points: [canvasPos],
                          color: selectedTool == Tool.eraser ? const Color(0x00000000) : paintColor,
                          stroke: selectedTool == Tool.eraser ? eraserStroke : paintStroke,
                        );
                        history.add(stroke);
                        strokes.add(stroke);
                        redoStack.clear();
                      } else if (selectedTool == Tool.shape) {
                        opacity = 0.0;
                        currentShape = Shape(
                          color: paintColor,
                          start: canvasPos,
                          end: canvasPos,
                          strokeWidth: paintStroke,
                          type: selectShape,
                        );
                      }
                      setState(() {
                        _renderCounter++;
                      });
                    },
                    onPointerMove: (PointerMoveEvent event) {
                      final canvasPos = _screenToCanvasSpace(event.localPosition);

                      // --- RESIZE LOGIC (Handles regular and immediate first-time dragging resize updates) ---
                      if (event.buttons == kPrimaryMouseButton &&
                          _isResizingImage &&
                          _selectedImage != null &&
                          _lastPointerCanvasPos != null) {
                        final deltaCanvas = canvasPos - _lastPointerCanvasPos!;
                        setState(() {
                          _selectedImage!.width = (_selectedImage!.width + deltaCanvas.dx).clamp(30.0, 800.0);
                          _selectedImage!.height = (_selectedImage!.height + deltaCanvas.dy).clamp(30.0, 800.0);
                          _lastPointerCanvasPos = canvasPos;
                          _renderCounter++;
                        });
                        return;
                      }

                      // --- RIGHT CLICK HANDLING ---
                      if (event.buttons == kSecondaryButton) {
                        if (_selectedImage != null && _isMovingImage && _lastPointerCanvasPos != null) {
                          final deltaCanvas = canvasPos - _lastPointerCanvasPos!;
                          setState(() {
                            _selectedImage!.position += deltaCanvas;
                            _lastPointerCanvasPos = canvasPos;
                            _renderCounter++;
                          });
                        } else if (_selectedImage == null) {
                          setState(() {
                            _transformationMatrix = _transformationMatrix.clone()
                              ..translate(event.delta.dx, event.delta.dy);
                            _renderCounter++;
                          });
                        }
                        return;
                      }

                      // Hand tool translation
                      if (selectedTool == Tool.hand && event.buttons == kPrimaryMouseButton) {
                        setState(() {
                          _transformationMatrix = _transformationMatrix.clone()
                            ..translate(event.delta.dx, event.delta.dy);
                          _renderCounter++;
                        });
                        return;
                      }

                      if (!_isDrawing) return;

                      // Normal brush engine operations
                      if (selectedTool == Tool.pen || selectedTool == Tool.eraser) {
                        if (strokes.isNotEmpty) {
                          strokes.last.points.add(canvasPos);
                        }
                      } else if (selectedTool == Tool.shape && currentShape != null) {
                        currentShape!.end = canvasPos;
                      }

                      setState(() {
                        _renderCounter++;
                      });
                    },
                    onPointerUp: (PointerUpEvent event) {
                      // Turn off first-time direct resize once user releases pointer click
                      if (_isResizingImage && _isFirstTimeImageResize) {
                        _isFirstTimeImageResize = false; 
                      }

                      _isMovingImage = false;
                      _isResizingImage = false;
                      _lastPointerCanvasPos = null;

                      if (!_isDrawing) return;
                      _isDrawing = false;

                      if (selectedTool == Tool.shape && currentShape != null) {
                        shapes.add(currentShape!);
                        history.add(currentShape!);
                        redoStack.clear();
                        currentShape = null;
                      }
                      setState(() {
                        _renderCounter++;
                      });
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
                              selectedImage: _selectedImage,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Toolbar(
                    width: width,
                    height: height,
                    onColorTap: _painterColor,
                    selectedColor: selectedColor,
                    onStrokeTap: _painterStroke,
                    selectedStroke: selectedStroke,
                    onClear: _clearCanvas,
                    onUndo: _undoStroke,
                    onRedo: _redoStroke,
                    onPenTap: _selectPen,
                    onEraserTap: _selectEraser,
                    tool: selectedTool,
                    onShapeSelected: _selectShape,
                    onHandTap: _selectHand,
                    opacity: opacity,
                    onGalleryTap: () {
                      _scaffoldKey.currentState?.openDrawer();
                    },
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