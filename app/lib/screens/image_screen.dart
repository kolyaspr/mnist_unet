import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '/models/tflite_model.dart';
import '/widgets/result_display.dart';

/// Экран для обработки и распознавания изображения
class ImageScreen extends StatefulWidget {
  // Изображение, которое будет обрабатываться
  final XFile imageFile;

  // Конструктор с обязательным параметром imageFile
  ImageScreen({required this.imageFile});

  @override
  _ImageScreenState createState() => _ImageScreenState();
}

/// Состояние экрана обработки изображения
class _ImageScreenState extends State<ImageScreen> {
  // Инициализация модели TensorFlow
  late TFLiteModel model;
  
  // Результаты распознавания (могут быть null до выполнения распознавания)
  List<dynamic>? predictions;
  
  // Флаг, указывающий на процесс обработки
  bool isProcessing = false;
  
  // Настройка инвертирования для светлого фона
  bool isLightBackground = true;
  
  // Файл изображения для обработки
  late File imageFile;

  /// Инициализация состояния
  @override
  void initState() {
    super.initState();
    // Создаем и загружаем модель
    model = TFLiteModel()..loadModel();
    // Преобразуем XFile в File для дальнейшей обработки
    imageFile = File(widget.imageFile.path);
  }

  /// Обработка изображения и получение предсказаний
  Future<void> processImage() async {
    // Устанавливаем флаг обработки
    setState(() => isProcessing = true);

    try {
      // Получаем предсказания от модели
      predictions = await model.classifyImage(
        imageFile,
        invert: isLightBackground,
      );
    } catch (e) {
      // Обработка ошибок
      print('Ошибка обработки изображения: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка при распознавании изображения')),
      );
    } finally {
      // Снимаем флаг обработки независимо от результата
      setState(() => isProcessing = false);
    }
  }

  /// Выбор нового изображения без возврата на предыдущий экран
  Future<void> pickNewImage(ImageSource source) async {
    try {
      // Запрашиваем новое изображение
      final newImage = await ImagePicker().pickImage(source: source);
      if (newImage != null) {
        // Обновляем состояние с новым изображением
        setState(() {
          imageFile = File(newImage.path);
          predictions = null; // Сбрасываем предыдущие предсказания
        });
      }
    } catch (e) {
      print('Ошибка выбора изображения: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Распознавание цифры'),
        actions: [
          // Кнопки для выбора нового изображения
          IconButton(
            icon: Icon(Icons.photo_library),
            onPressed: () => pickNewImage(ImageSource.gallery),
            tooltip: 'Выбрать другое изображение',
          ),
          IconButton(
            icon: Icon(Icons.camera_alt),
            onPressed: () => pickNewImage(ImageSource.camera),
            tooltip: 'Сделать новое фото',
          ),
        ],
      ),
      body: Column(
        children: [
          // Область просмотра изображения
          Expanded(
            flex: 3,
            child: Container(
              margin: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Image.file(imageFile, fit: BoxFit.contain),
              ),
            ),
          ),

          // Переключатель типа фона
          SwitchListTile(
            title: Text('Цифра на светлом фоне'),
            subtitle: Text('Включите, если цифра темная на светлом фоне'),
            value: isLightBackground,
            onChanged: (value) => setState(() => isLightBackground = value),
          ),

          // Кнопка распознавания
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                // Блокируем кнопку во время обработки
                onPressed: isProcessing ? null : processImage,
                child:
                    isProcessing
                        ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                        : Text('Распознать цифру'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),

          // Область результатов
          Expanded(
            flex: 2,
            child: Container(
              margin: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  // Показываем результаты, если они есть, иначе - подсказку
                  predictions != null
                      ? SingleChildScrollView(
                        child: ResultDisplay(predictions: predictions!),
                      )
                      : Center(
                        child: Text(
                          'Нажмите "Распознать цифру" для классификации',
                        ),
                      ),
            ),
          ),
        ],
      ),
    );
  }

  /// Освобождение ресурсов при уничтожении виджета
  @override
  void dispose() {
    // Закрываем модель TF Lite
    model.close();
    super.dispose();
  }
}