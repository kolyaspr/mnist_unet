import 'dart:io';
import 'package:tflite_flutter/tflite_flutter.dart';
import '/utils/image_processor.dart';

/// Класс TFLiteModel отвечает за загрузку модели и выполнение инференса
class TFLiteModel {
  // Интерпретатор TF Lite, который будет выполнять модель
  Interpreter? _interpreter;
  
  // Флаг, указывающий, загружена ли модель
  bool _isModelLoaded = false;

  // Геттер для проверки загрузки модели
  bool get isModelLoaded => _isModelLoaded;

  /// Асинхронный метод для загрузки модели TensorFlow Lite из assets
  Future<void> loadModel() async {
    // Если модель уже загружена, не загружаем её повторно
    if (_isModelLoaded) return;

    try {
      // Загружаем модель из ресурсов приложения
      _interpreter = await Interpreter.fromAsset('assets/mnist_model.tflite');
      _isModelLoaded = true;
      print('Модель MNIST успешно загружена');
    } catch (e) {
      print('Ошибка загрузки модели: $e');
      rethrow;
    }
  }

  /// Классификация изображения из файла
  /// Параметр invert позволяет инвертировать изображение (для темных цифр на светлом фоне)
  Future<List<dynamic>> classifyImage(File file, {bool invert = false}) async {
    // Проверяем, загружена ли модель; если нет - загружаем
    if (!_isModelLoaded) await loadModel();

    // Обрабатываем изображение через ImageProcessor
    final processedImage = await ImageProcessor.processImageFile(
      file,
      invert: invert,
    );
    
    // Запускаем инференс на обработанном изображении
    return runInference(processedImage);
  }

  /// Запуск инференса на обработанном изображении
  Future<List<dynamic>> runInference(List<List<double>> processedImage) async {
    // Проверка, загружена ли модель
    if (_interpreter == null) throw Exception('Модель не загружена');

    try {
      // Преобразуем 2D-массив [28x28] в 4D-тензор [1,28,28,1] для модели MNIST
      // Формат [batch_size, height, width, channels]
      List<List<List<List<double>>>> input = [
        List.generate(
          28,
          (y) => List.generate(28, (x) => [processedImage[y][x]]),
        ),
      ];

      // Выходной тензор [1,10] для 10 классов цифр (от 0 до 9)
      List<List<double>> output = [List.filled(10, 0.0)];

      // Запуск модели с подготовленными входными и выходными данными
      _interpreter!.run(input, output);

      // Формирование результатов: для каждой цифры [цифра, вероятность]
      final results = List.generate(10, (i) => [i, output[0][i]]);
      
      // Сортируем результаты по убыванию вероятности
      results.sort((a, b) => (b[1] as double).compareTo(a[1] as double));

      return results;
    } catch (e) {
      print('Ошибка инференса: $e');
      rethrow;
    }
  }

  /// Закрытие интерпретатора и освобождение ресурсов
  void close() {
    if (_interpreter != null) {
      _interpreter!.close();
      _isModelLoaded = false;
    }
  }
}