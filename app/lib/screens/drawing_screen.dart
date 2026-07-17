import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../models/tflite_model.dart';
import '../widgets/result_display.dart';
import '../widgets/drawing_canvas.dart';
import '../utils/drawing_converter.dart';

class DrawingScreen extends StatefulWidget {
  const DrawingScreen({Key? key}) : super(key: key);

  @override
  State<DrawingScreen> createState() => _DrawingScreenState();
}

class _DrawingScreenState extends State<DrawingScreen> {
  final TFLiteModel _model = TFLiteModel();
  List<dynamic>? _predictions;
  bool _isProcessing = false;
  final GlobalKey<DrawingCanvasState> _canvasKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _model.loadModel();
  }

  Future<void> _recognize() async {
    setState(() => _isProcessing = true);
    try {
      // Экспорт и конвертация
      final ui.Image drawnImage = await _canvasKey.currentState!.exportToImage();
      final processedData = await DrawingConverter.convertToMnistFormat(drawnImage);
      
      // Инференс
      final predictions = await _model.runInference(processedData);
      setState(() => _predictions = predictions);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _model.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Адаптивная верстка под портрет/альбом
    return Scaffold(
      appBar: AppBar(title: const Text('Рисование цифры MNIST')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscape = constraints.maxWidth > constraints.maxHeight;
          return Flex(
            direction: isLandscape ? Axis.horizontal : Axis.vertical,
            children: [
              Expanded(
                flex: isLandscape ? 3 : 4,
                child: DrawingCanvas(
                  key: _canvasKey,
                  onRecognize: _recognize,
                  isProcessing: _isProcessing,
                ),
              ),
              Expanded(
                flex: isLandscape ? 2 : 3,
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: _predictions == null
                      ? const Center(child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('Нарисуйте цифру и нажмите "Распознать"', textAlign: TextAlign.center),
                        ))
                      : SingleChildScrollView(child: ResultDisplay(predictions: _predictions!)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}