import 'package:flutter/material.dart';
import 'package:voprosnik/services/user_storage.dart';

import '../services/test_storage.dart';
import '../models/test_file.dart';
import 'quiz_page.dart';

class LoginPage extends StatefulWidget {
  final TestFile test;

  const LoginPage({super.key, required this.test});

  @override
  State<LoginPage> createState() => _LoginPagesState();
}

class _LoginPagesState extends State<LoginPage> {
  final TextEditingController _userController = TextEditingController();
  final UserStorage _userStorage = UserStorage();
  final TestStorage _testStorage = TestStorage();

  Future<void> _authorize() async {
    final userId = _userController.text.trim();

    if (userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите идентификатор пользователя')),
      );
      return;
    }

    try {
      var user = await _userStorage.getUser(userId);

      //user ??= await _userStorage.createUser(userId);
      if (user == null) {
        user = await _userStorage.createUser(userId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Пользователь ${user['name']} создан.')),
        );
      }

      if (!mounted) return;

      final questions = await _testStorage.getQuestions(widget.test);
      final topics = user['topics'] as Map<String, dynamic>;
      final topic = topics[widget.test.idDB];

      if (topic == null) {
        topics[widget.test.idDB] = <String, dynamic>{'question_stats': <int>[]};
        await _userStorage.saveUser(userId, user);
      }

      //статистику правильных ответов
      final currentTopic = topics[widget.test.idDB] as Map<String, dynamic>;
      final questionStats = currentTopic['question_stats'] as List;

      //список вопросов, на которые пользователь ещё не ответил правильно
      final availableQuestions = questions
          .where((question) => !questionStats.contains(question.id))
          .toList();

      //ограничить количество доступных вопросов значением questions_per_session из настроек файла пользователя.
      final questionsPerSession = user['questions_per_session'] as int;

      //проверка, хватает ли доступных вопросов для тестирования.Это остановит запуск теста, если пользователь ответил правильно на все вопросы.
      if (availableQuestions.isEmpty) {
        throw const FormatException('Нет доступных вопросов для тестирования');
      }

      //случайные вопросы для текущего тестирования.Если доступных вопросов меньше заданного количества, приложение выберет все доступные вопросы.
      availableQuestions.shuffle();
      final selectedQuestions = availableQuestions
          .take(questionsPerSession)
          .toList();
      //shuffle() перемешивает доступные вопросы.take() ограничивает количество вопросов.

      debugPrint('Выбрано вопросов: ${selectedQuestions.length}');

      if (!mounted) return;

      debugPrint('Загружено вопросов: ${questions.length}');

      debugPrint('Пользователь загружен: ${user['name']}');

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Пользователь ${user['name']} загружен')),
      // );

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => QuizPage(
            test: widget.test,
            questions: selectedQuestions,
            userId: userId,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка авторизации: $e')));
    }
  }

  @override
  void dispose() {
    _userController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Авторизация')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(widget.test.title),
            const SizedBox(height: 20),
            TextField(
              controller: _userController,
              decoration: const InputDecoration(
                labelText: 'Идентификатор пользователя',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _authorize,
                child: const Text('Продолжить'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
