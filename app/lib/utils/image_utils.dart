// lib/utils/image_utils.dart
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img; // Уже был в твоём оригинале
import 'dart:io';

class ImageUtils {
  /// Преобразует ui.Image в PNG-байты
  static Future<Uint8List> imageToPngBytes(ui.Image image) async {
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  /// Сохраняет ui.Image во временный файл и возвращает File
  static Future<File> saveImageToTempFile(ui.Image image, {String name = 'processed'}) async {
    final bytes = await imageToPngBytes(image);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$name.png');
    await file.writeAsBytes(bytes);
    return file;
  }

  /// Конвертирует ui.Image в объект img.Image (из пакета image) для дальнейшей обработки
  static Future<img.Image> uiImageToImgImage(ui.Image uiImage) async {
    final bytes = await imageToPngBytes(uiImage);
    return img.decodeImage(bytes)!;
  }

  /// Изменяет размер img.Image до заданных width/height
  static img.Image resizeImage(img.Image image, int width, int height) {
    return img.copyResize(image, width: width, height: height);
  }

  /// Нормализует значения пикселей img.Image в диапазон [0,1] и возвращает 3D список [H, W, 3]
  static List<List<List<double>>> imageToNormalizedTensor(img.Image image) {
    final h = image.height;
    final w = image.width;
    final tensor = List.generate(h, (_) => List.generate(w, (_) => List.filled(3, 0.0)));

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final pixel = image.getPixel(x, y);
        tensor[y][x][0] = pixel.r / 255.0;
        tensor[y][x][1] = pixel.g / 255.0;
        tensor[y][x][2] = pixel.b / 255.0;
      }
    }
    return tensor;
  }

  // 👇 НОВЫЙ МЕТОД: ресайз ui.Image до нужных размеров (для пропорций оригинала)
  static Future<ui.Image> resizeUiImage(ui.Image source, int targetWidth, int targetHeight) async {
    // Конвертируем ui.Image → img.Image через PNG-байты
    final imgImage = await uiImageToImgImage(source);
    
    // Ресайзим до целевых размеров
    final resized = img.copyResize(
      imgImage,
      width: targetWidth,
      height: targetHeight,
      interpolation: img.Interpolation.linear,
    );
    
    // Конвертируем обратно в ui.Image
    final pngBytes = Uint8List.fromList(img.encodePng(resized));
    final codec = await ui.instantiateImageCodec(pngBytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}