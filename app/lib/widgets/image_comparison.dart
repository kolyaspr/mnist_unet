// lib/widgets/image_comparison.dart
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:io';

class ImageComparison extends StatelessWidget {
  final File? originalFile;
  final ui.Image? processedImage;
  final bool isVertical; // true - вертикальное расположение, false - горизонтальное

  const ImageComparison({
    Key? key,
    this.originalFile,
    this.processedImage,
    this.isVertical = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (originalFile == null && processedImage == null) {
      return Center(child: Text('Изображение не выбрано'));
    }
    
    final originalWidget = originalFile != null
        ? Image.file(originalFile!, fit: BoxFit.contain)
        : Container(color: Colors.grey[300], child: Center(child: Text('Нет оригинала')));
    
    final processedWidget = processedImage != null
        ? RawImage(image: processedImage, fit: BoxFit.contain)
        : Container(color: Colors.grey[300], child: Center(child: Text('Нет обработки')));
    
    if (isVertical) {
      return Column(
        children: [
          Expanded(child: _buildCard(originalWidget, 'Оригинал')),
          SizedBox(height: 8),
          Expanded(child: _buildCard(processedWidget, 'Обработано')),
        ],
      );
    } else {
      return Row(
        children: [
          Expanded(child: _buildCard(originalWidget, 'Оригинал')),
          SizedBox(width: 8),
          Expanded(child: _buildCard(processedWidget, 'Обработано')),
        ],
      );
    }
  }
  
  Widget _buildCard(Widget imageWidget, String title) {
    return Card(
      elevation: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: imageWidget),
        ],
      ),
    );
  }
}