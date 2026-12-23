import 'package:flutter/material.dart';

class StatisticsPage extends StatelessWidget {
  final int totalQuestions;
  final int _correctAnswers;
  final int _wrongAnswers;

  const StatisticsPage({
    super.key,
    required this.totalQuestions,
    required this._correctAnswers,
    required this._wrongAnswers,
  });

  //расчёт процента правильных ответов
  double get correctPercent {
    if (totalQuestions == 0) return 0;

    return _correctAnswers /
        totalQuestions *
        100; //Метод вернёт процент правильных ответов.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Статистика')),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Всего вопросов: $totalQuestions'),
          Text('Правильных ответов: $_correctAnswers'),
          Text('Неправильных ответов $_wrongAnswers'),
          Text('Результат: ${correctPercent.toStringAsFixed(1)}%'),
        ],
      ),
    );
  }
}
