import 'package:flutter/material.dart';
import '/screens/home_screen.dart';

/// Точка входа в приложение
void main() {
  // Запуск приложения с корневым виджетом MyApp
  runApp(MyApp());
}

/// Корневой виджет приложения, определяющий глобальные настройки
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Отключаем баннер 'Debug' в правом верхнем углу
      debugShowCheckedModeBanner: false,
      
      // Название приложения
      title: 'Kolyas_MNIST',
      
      // Настройка темы приложения
      theme: ThemeData(
        // Основной цвет приложения
        primarySwatch: Colors.blue,
        
        // Адаптивная плотность элементов в зависимости от платформы
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      
      // Домашний экран приложения
      home: HomeScreen(),
    );
  }
}