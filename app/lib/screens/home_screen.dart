import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '/screens/image_screen.dart';
import '/screens/drawing_screen.dart';
import '/screens/unet_screen.dart';

/// Начальный экран приложения с выбором источника изображения
class HomeScreen extends StatelessWidget {
  final ImagePicker _picker = ImagePicker();

  // Бело-кремовая цветовая схема
static const Color _primaryColor = Color(0xFF3F51B5);
static const Color _secondaryColor = Color(0xFF7B1FA2);
static const Color _backgroundCream = Color(0xFFF4F6FB);
static const Color _backgroundLight = Color(0xFFFFFFFF);
static const Color _cardBackground = Color(0xFFFFFFFF);
static const Color _textPrimary = Color(0xFF1F2937);
static const Color _textSecondary = Color(0xFF6B7280);
static const Color _dividerColor = Color(0xFFD9DFEA);

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundCream,
      body: SafeArea(
        child: Column(children: [Expanded(child: _buildContent(context))]),
      ),
    );
  }

  /// Основной контент с кнопками
  Widget _buildContent(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),

          // Подсказка без иконки
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _backgroundLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _dividerColor),
            ),
            child: const Text(
              'Загрузите изображение или нарисуйте цифру для анализа нейросетью',
              style: TextStyle(
                color: _textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 32),

          // Секция: Классификация
          _buildSectionTitle('Классификация цифр', Icons.numbers),
          const SizedBox(height: 12),
          _buildOptionCard(
            context,
            icon: Icons.photo_library,
            iconColor: Colors.blue,
            title: 'Из галереи',
            subtitle: 'Выберите фото из альбома',
            onPressed: () => _pickImage(context, ImageSource.gallery),
          ),
          const SizedBox(height: 12),
          _buildOptionCard(
            context,
            icon: Icons.camera_alt,
            iconColor: Colors.green,
            title: 'Сделать фото',
            subtitle: 'Снимите цифру на камеру',
            onPressed: () => _pickImage(context, ImageSource.camera),
          ),
          const SizedBox(height: 12),
          _buildOptionCard(
            context,
            icon: Icons.edit,
            iconColor: Colors.orange,
            title: 'Нарисовать',
            subtitle: 'Создайте цифру вручную',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DrawingScreen()),
            ),
          ),

          const SizedBox(height: 28),

          // Разделитель
          Container(
            height: 1,
            color: _dividerColor,
            margin: const EdgeInsets.symmetric(vertical: 8),
          ),

          const SizedBox(height: 20),

          // Секция: Сегментация
          _buildSectionTitle('Сегментация', Icons.grid_on),
          const SizedBox(height: 12),
          _buildOptionCard(
            context,
            icon: Icons.brush,
            iconColor: _secondaryColor,
            title: 'U-Net обработка',
            subtitle: 'Сегментируйте объекты на изображении',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => UNetScreen()),
            ),
            isHighlighted: true,
          ),
const SizedBox(height: 28),

Container(
  width: double.infinity,
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: _backgroundLight,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: _dividerColor),
  ),
  child: const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Практическая работа №4',
        style: TextStyle(
          color: _textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      SizedBox(height: 8),
      Text(
        'Развертывание моделей глубокого обучения в среде Flutter',
        style: TextStyle(
          color: _textSecondary,
          fontSize: 14,
          height: 1.5,
        ),
      ),
      SizedBox(height: 12),
      Divider(),
      SizedBox(height: 8),
      Text(
        'Автор: Колясинский Степан',
        style: TextStyle(
          color: _textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  ),
),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  /// Заголовок секции
  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: _primaryColor, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: _textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// Карточка опции с современным дизайном
  Widget _buildOptionCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onPressed,
    bool isHighlighted = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _cardBackground,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isHighlighted ? 0.12 : 0.06),
                blurRadius: isHighlighted ? 20 : 12,
                offset: const Offset(0, 3),
              ),
            ],
            border: isHighlighted
                ? Border.all(color: _secondaryColor.withOpacity(0.4), width: 2)
                : Border.all(color: _dividerColor),
          ),
          child: Row(
            children: [
              // Иконка в круглом контейнере
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 26),
              ),
              const SizedBox(width: 16),
              // Текст
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: _textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              // Стрелка
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _backgroundCream,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.arrow_forward_ios,
                  color: _textSecondary,
                  size: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Метод для выбора изображения из галереи или камеры
  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);

      if (image != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ImageScreen(imageFile: image),
          ),
        );
      }
    } catch (e) {
      print('Ошибка при выборе изображения: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Не удалось получить изображение'),
            backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
