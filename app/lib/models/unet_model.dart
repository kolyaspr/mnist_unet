import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'dart:io';

class UNetModel {
  Interpreter? _interpreter;
  bool _isLoaded = false;

  int inputHeight = 256;
  int inputWidth = 256;
  int outputHeight = 256;
  int outputWidth = 256;
  int outputChannels = 8;

  bool get isLoaded => _isLoaded;

  Future<void> loadModel() async {
    if (_isLoaded) return;
    try {
      _interpreter = await Interpreter.fromAsset('assets/model_quant.tflite');
      _isLoaded = true;
      print('U-Net модель загружена');
      print('Input shape: ${_interpreter!.getInputTensor(0).shape}');
      print('Output shape: ${_interpreter!.getOutputTensor(0).shape}');
    } catch (e) {
      print('Ошибка загрузки: $e');
      rethrow;
    }
  }

  Future<ui.Image> processImage(File imageFile) async {
    if (!_isLoaded) await loadModel();

    final bytes = await imageFile.readAsBytes();
    final originalImage = img.decodeImage(bytes);
    if (originalImage == null) throw Exception('Не удалось декодировать');

    final resized = img.copyResize(originalImage, width: inputWidth, height: inputHeight);
    final inputTensor = _prepareInputTensor(resized);

    var outputTensor = List.generate(1, (_) =>
        List.generate(outputHeight, (_) =>
            List.generate(outputWidth, (_) => List.filled(outputChannels, 0))));

    _interpreter!.run(inputTensor, outputTensor);
    return await _tensorToImage(outputTensor[0]);
  }

  List<List<List<List<int>>>> _prepareInputTensor(img.Image image) {
    final h = image.height;
    final w = image.width;
    final tensor = List.generate(1, (_) =>
        List.generate(h, (_) =>
            List.generate(w, (_) => List.filled(3, 0))));

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();

        tensor[0][y][x][0] = r - 128;
        tensor[0][y][x][1] = g - 128;
        tensor[0][y][x][2] = b - 128;
      }
    }
    return tensor;
  }

Future<ui.Image> _tensorToImage(List<List<List<int>>> tensor) async {
  final height = tensor.length;
  final width = tensor[0].length;
  final buffer = Uint8List(width * height * 4);
  int index = 0;

  // Палитра цветов для 8 классов (RGB)
  final List<List<int>> palette = [
    [0, 0, 0],       // класс 0 - чёрный (фон)
    [255, 0, 0],     // класс 1 - красный
    [0, 255, 0],     // класс 2 - зелёный
    [0, 0, 255],     // класс 3 - синий
    [255, 255, 0],   // класс 4 - жёлтый
    [255, 0, 255],   // класс 5 - пурпурный
    [0, 255, 255],   // класс 6 - голубой
    [128, 128, 128], // класс 7 - серый
  ];

  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      // Находим класс с максимальным значением (argmax)
      int maxClass = 0;
      int maxValue = tensor[y][x][0];
      for (int c = 1; c < outputChannels; c++) {
        if (tensor[y][x][c] > maxValue) {
          maxValue = tensor[y][x][c];
          maxClass = c;
        }
      }
      
      // Берём цвет из палитры для найденного класса
      final color = palette[maxClass % palette.length];
      
      int r = (color[0]).clamp(0, 255);
      int g = (color[1]).clamp(0, 255);
      int b = (color[2]).clamp(0, 255);

      buffer[index] = r;
      buffer[index + 1] = g;
      buffer[index + 2] = b;
      buffer[index + 3] = 255;
      index += 4;
    }
  }

  final immutableBuffer = await ui.ImmutableBuffer.fromUint8List(buffer);
  final descriptor = ui.ImageDescriptor.raw(
    immutableBuffer,
    width: width,
    height: height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  final frame = await codec.getNextFrame();
  return frame.image;
}

  void close() {
    _interpreter?.close();
    _isLoaded = false;
  }
}