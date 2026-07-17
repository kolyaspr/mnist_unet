import 'dart:ui' as ui;
import 'package:image/image.dart' as img;

class DrawingConverter {
  /// Преобразует ui.Image с холста в формат 28x28 для MNIST
  static Future<List<List<double>>> convertToMnistFormat(ui.Image image) async {
    // 1. Экспорт в PNG
    final pngBytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (pngBytes == null) throw Exception('Не удалось получить байты изображения');

    // 2. Декодирование
    final decodedImage = img.decodeImage(pngBytes.buffer.asUint8List());
    if (decodedImage == null) throw Exception('Ошибка декодирования PNG');

    // 3. Ресайз и Grayscale
    final resized = img.copyResize(decodedImage, width: 28, height: 28);
    final grayscale = img.grayscale(resized);

    // 4. Нормализация [0.0, 1.0]
    final result = List.generate(28, (_) => List.filled(28, 0.0));
    for (int y = 0; y < 28; y++) {
      for (int x = 0; x < 28; x++) {
        final pixel = grayscale.getPixel(x, y);
        result[y][x] = pixel.r / 255.0; // Белый штрих -> ~1.0, Фон -> ~0.0
      }
    }
    return result;
  }
}