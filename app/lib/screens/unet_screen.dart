import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image/image.dart' as img;

import '../models/unet_model.dart';
import '../widgets/image_comparison.dart';
import '../utils/image_utils.dart';

class UNetScreen extends StatefulWidget {
  @override
  _UNetScreenState createState() => _UNetScreenState();
}

class _UNetScreenState extends State<UNetScreen> {
  final ImagePicker _picker = ImagePicker();
  late UNetModel _model;
  
  File? _originalFile;
  ui.Image? _processedImage;
  bool _isProcessing = false;
  
  int? _originalWidth;
  int? _originalHeight;

  @override
  void initState() {
    super.initState();
    _model = UNetModel();
    _model.loadModel();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(source: source);
      if (picked != null) {
        final bytes = await File(picked.path).readAsBytes();
        final decoded = img.decodeImage(bytes);
        
        setState(() {
          _originalFile = File(picked.path);
          _originalWidth = decoded?.width;
          _originalHeight = decoded?.height;
          _processedImage = null;
        });
      }
    } catch (e) {
      _showSnackBar('Ошибка выбора изображения: $e');
    }
  }

  Future<void> _processImage() async {
    if (_originalFile == null) {
      _showSnackBar('Сначала выберите изображение');
      return;
    }
    
    setState(() => _isProcessing = true);
    try {
      // Получаем результат от модели (256×256)
      final result = await _model.processImage(_originalFile!);
      
      if (_originalWidth != null && _originalHeight != null) {
        _processedImage = await ImageUtils.resizeUiImage(
          result,
          _originalWidth!,
          _originalHeight!,
        );
      } else {
        _processedImage = result;
      }
      
      setState(() => _isProcessing = false);
      _showSnackBar('Изображение обработано!');
    } catch (e) {
      setState(() => _isProcessing = false);
      _showSnackBar('Ошибка обработки: $e');
    }
  }

  Future<void> _shareImage() async {
    if (_processedImage == null) {
      _showSnackBar('Нет обработанного изображения');
      return;
    }
    try {
      final tempFile = await ImageUtils.saveImageToTempFile(_processedImage!);
      await Share.shareXFiles(
        [XFile(tempFile.path)],
        text: 'Результат обработки U-Net',
      );
    } catch (e) {
      _showSnackBar('Ошибка при попытке поделиться: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _model.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        final isPortrait = orientation == Orientation.portrait;
        final useVertical = isPortrait;
        return Scaffold(
          appBar: AppBar(
            title: Text('U-Net обработка'),
            actions: [
              if (_processedImage != null)
                IconButton(
                  icon: Icon(Icons.share),
                  onPressed: _shareImage,
                  tooltip: 'Поделиться результатом',
                ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ImageComparison(
                    originalFile: _originalFile,
                    processedImage: _processedImage,
                    isVertical: useVertical,
                  ),
                ),
              ),
              if (_isProcessing) LinearProgressIndicator(),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: Icon(Icons.photo_library),
                        label: Text('Галерея'),
                        onPressed: _isProcessing ? null : () => _pickImage(ImageSource.gallery),
                      ),
                      ElevatedButton.icon(
                        icon: Icon(Icons.camera_alt),
                        label: Text('Камера'),
                        onPressed: _isProcessing ? null : () => _pickImage(ImageSource.camera),
                      ),
                      ElevatedButton.icon(
                        icon: Icon(Icons.auto_awesome),
                        label: Text('Обработать'),
                        onPressed: (_originalFile != null && !_isProcessing) ? _processImage : null,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}