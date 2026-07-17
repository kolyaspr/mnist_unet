import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;

// Модель данных
class DrawingStroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  DrawingStroke({
    required this.points,
    this.color = Colors.white,
    this.strokeWidth = 28.0,
  });
}

// CustomPainter с плавным отрисовыванием
class DrawingPainter extends CustomPainter {
  final List<DrawingStroke> strokes;
  DrawingPainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round      // Круглые концы линий
        ..strokeJoin = StrokeJoin.round    // Круглые стыки
        ..style = PaintingStyle.stroke     // Режим обводки (не заливка)
        ..isAntiAlias = true;              // Сглаживание краёв

      if (stroke.points.length >= 2) {
        final path = Path()
          ..moveTo(stroke.points.first.dx, stroke.points.first.dy);


        for (int i = 1; i < stroke.points.length; i++) {
          path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
        }
        canvas.drawPath(path, paint);
      } else if (stroke.points.isNotEmpty) {
        // Одиночное касание → круг вместо точки
        canvas.drawCircle(stroke.points.first, stroke.strokeWidth / 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Виджет холста
class DrawingCanvas extends StatefulWidget {
  final VoidCallback onRecognize;
  final bool isProcessing;
  const DrawingCanvas({
    required this.onRecognize,
    this.isProcessing = false,
    Key? key,
  }) : super(key: key);

  @override
  DrawingCanvasState createState() => DrawingCanvasState();
}

class DrawingCanvasState extends State<DrawingCanvas> {
  final List<DrawingStroke> _strokes = [];
  DrawingStroke? _currentStroke;
  final GlobalKey _boundaryKey = GlobalKey();

  // Экспорт холста в ui.Image
  Future<ui.Image> exportToImage() async {
    final RenderRepaintBoundary boundary =
        _boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    // pixelRatio: 1.0 гарантирует, что экспорт будет в логических пикселях экрана,
    return await boundary.toImage(pixelRatio: 1.0);
  }

  void clear() {
    setState(() {
      _strokes.clear();
      _currentStroke = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black, // Фон для MNIST
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(8),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (details) {
                setState(() => _currentStroke = DrawingStroke(
                  points: [details.localPosition],
                ));
              },
              onPanUpdate: (details) {
                setState(() {
                  if (_currentStroke != null) {
                    // Создаём новую копию списка → триггерим shouldRepaint
                    _currentStroke = DrawingStroke(
                      points: [..._currentStroke!.points, details.localPosition],
                      color: _currentStroke!.color,
                      strokeWidth: _currentStroke!.strokeWidth,
                    );
                  }
                });
              },
              onPanEnd: (_) {
                setState(() {
                  if (_currentStroke != null) {
                    _strokes.add(_currentStroke!);
                    _currentStroke = null;
                  }
                });
              },
              child: RepaintBoundary(
                key: _boundaryKey,
                child: CustomPaint(
                  painter: DrawingPainter(
                    strokes: [..._strokes, if (_currentStroke != null) _currentStroke!],
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Очистить'),
                  onPressed: clear,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[300],
                    foregroundColor: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  icon: widget.isProcessing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(widget.isProcessing ? 'Распознаю...' : 'Распознать'),
                  onPressed: widget.isProcessing ? null : widget.onRecognize,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}