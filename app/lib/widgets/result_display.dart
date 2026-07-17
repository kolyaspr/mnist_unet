import 'package:flutter/material.dart';

/// Виджет для отображения результатов распознавания цифр
class ResultDisplay extends StatelessWidget {
  // Список предсказаний с вероятностями
  // Каждый элемент - пара [цифра, вероятность]
  final List<dynamic> predictions;

  // Конструктор с обязательным параметром predictions
  ResultDisplay({required this.predictions});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Блок с основным предсказанием (первый элемент списка)
          Text(
            'Прогноз: ${predictions[0][0]}',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            // Форматирование вероятности в проценты с двумя знаками после запятой
            'Уверенность: ${(predictions[0][1] * 100).toStringAsFixed(2)}%',
            style: TextStyle(fontSize: 16),
          ),
          Divider(height: 24),

          // Заголовок для полного списка предсказаний
          Text(
            'Результаты распознавания:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 8),

          // Генерация списка всех предсказаний
          // List.generate создает список виджетов для каждого предсказания
          ...List.generate(predictions.length, (index) {
            // Извлекаем цифру и вероятность
            final digit = predictions[index][0];
            final confidence = predictions[index][1] * 100;

            return Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  // Контейнер с цифрой
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      // Особое оформление для цифры с наибольшей вероятностью
                      border: Border.all(
                        color: index == 0 ? Colors.blue : Colors.grey,
                      ),
                      borderRadius: BorderRadius.circular(4),
                      color: index == 0 ? Colors.blue.withOpacity(0.1) : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$digit',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight:
                            index == 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  // Полоса прогресса и текст
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Цифра $digit'),
                        // Линейный индикатор прогресса для визуализации вероятности
                        LinearProgressIndicator(
                          value: predictions[index][1],
                          backgroundColor: Colors.grey.shade200,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  // Процентное значение вероятности
                  Text(
                    '${confidence.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontWeight:
                          index == 0 ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}