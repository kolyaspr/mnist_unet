import 'dart:io';
import 'package:image/image.dart' as img;

/// Класс для обработки изображений перед передачей в модель MNIST
class ImageProcessor {
  /// Обрабатывает файл изображения для подготовки к модели MNIST
  /// Параметр invert позволяет контролировать инвертирование цветов
  static Future<List<List<double>>> processImageFile(
    File file, {
    bool invert = false,
  }) async {
    // Чтение файла изображения в байты
    final imageBytes = await file.readAsBytes();
    
    // Декодирование байтов в объект изображения
    final image = img.decodeImage(imageBytes);

    // Проверка на успешное декодирование
    if (image == null) throw Exception('Не удалось декодировать изображение');

    // Автоматическое определение необходимости инвертирования, если не указано явно
    if (invert == null) invert = _shouldInvert(image);

    // Обработка изображения с помощью приватного метода
    return _processImage(image, invert: invert);
  }

  /// Приватный метод для обработки изображения
  static List<List<double>> _processImage(
    img.Image image, {
    required bool invert,
  }) {
    // Изменение размера до 28x28 и преобразование в оттенки серого
    // 28x28 - размер, требуемый моделью MNIST
    final grayscaleImage = img.grayscale(
      img.copyResize(image, width: 28, height: 28),
    );

    // Создание 2D-массива 28x28 для хранения нормализованных значений пикселей
    final processedData = List.generate(28, (_) => List<double>.filled(28, 0));

    // Заполнение массива значениями пикселей
    for (int y = 0; y < 28; y++) {
      for (int x = 0; x < 28; x++) {
        // Получение пикселя по координатам
        final pixel = grayscaleImage.getPixel(x, y);

        // Получение значения яркости (для grayscale все каналы равны)
        int pixelValue = pixel.r.toInt();

        // Инвертирование при необходимости (для цифр на светлом фоне)
        if (invert) pixelValue = 255 - pixelValue;

        // Нормализация до диапазона [0,1]
        // Модель ожидает значения в этом диапазоне
        processedData[y][x] = pixelValue / 255.0;
      }
    }

    return processedData;
  }

  /// Проверяет, нужно ли инвертировать изображение (светлый фон)
  /// Анализирует яркость по краям изображения
  static bool _shouldInvert(img.Image image) {
    // Анализ краев изображения для определения фона
    int sumBrightness = 0;
    int pixelCount = 0;

    // Проверяем пиксели по периметру (5 пикселей с каждого края)
    for (int x = 0; x < image.width; x++) {
      for (int y = 0; y < image.height; y++) {
        if (x < 5 || x >= image.width - 5 || y < 5 || y >= image.height - 5) {
          final pixel = image.getPixel(x, y);
          
          // Вычисление яркости по формуле для преобразования RGB в яркость
          final brightness =
              (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b).round();
          
          sumBrightness += brightness;
          pixelCount++;
        }
      }
    }

    // Светлый фон (>127) требует инвертирования
    // Возвращаем true, если средняя яркость больше 127 (середина диапазона 0-255)
    return (sumBrightness / pixelCount) > 127;
  }
}