import 'package:flutter/material.dart';

import '../models/question.dart';
import '../models/test_file.dart';
import '../models/answer.dart';
import '../services/user_storage.dart';

//import 'statistics_page.dart';

class QuizPage extends StatefulWidget {
  final TestFile test;
  final List<Question> questions;
  final String userId;
  final int? initialQuestionId;
  final bool periodicMode;

  const QuizPage({
    super.key,
    required this.test,
    required this.questions,
    required this.userId,
    this.initialQuestionId,
    this.periodicMode = false,
  });

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final UserStorage _userStorage = UserStorage();
  int _currentQuestionIndex = 0;
  int _correctAnswers = 0;
  int _wrongAnswers = 0;
  late List<Answer>
  _shuffledAnswers; //хранит перемешанные ответы текущего вопроса
  bool _answered = false;
  bool _isFinished = false;
  Answer? _selectedAnswer;
  final List<int> _correctQuestionIds =
      []; //список ID вопросов с правильными ответами.

  //Это свойство возвращает вопрос по текущему индексу.
  Question get _currentQuestion => widget.questions[_currentQuestionIndex];

  @override
  void initState() {
    //Метод выполняется один раз при создании экрана.
    super.initState();

    if (widget.initialQuestionId != null) {
      final index = widget.questions.indexWhere(
        (question) => question.id == widget.initialQuestionId,
      );
      if (index >= 0) {
        _currentQuestionIndex = index;
      }
    }

    _shuffledAnswers = List.of(_currentQuestion.answers);
    _shuffledAnswers.shuffle();
  }

  //Проверить правильность ответа.
  //Увеличить соответствующий счётчик.
  void _checkAnswer(Answer answer) {
    if (_answered) return;

    setState(() {
      _answered = true;
      _selectedAnswer = answer;

      if (answer.correct) {
        _correctAnswers++;
        _correctQuestionIds.add(_currentQuestion.id);
      } else {
        _wrongAnswers++;
      }
    });

    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(
    //     content: Text(
    //       answer.correct ? 'Правильный ответ' : 'Неправильный ответ',
    //     ),
    //   ),
    // );

    if (!answer.correct) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Неправильный ответ')));
    }
  }

  //  метод _nextQuestion().
  //  - увеличивать индекс вопроса;
  //  - сбрасывать _answered;
  //  - очищать _selectedAnswer;
  //  - перемешивать варианты следующего вопроса.

  void _nextQuestion() {
    //проверку последнего вопроса перед переходом. Это предотвратит выход за границы списка.
    if (_currentQuestionIndex >= widget.questions.length - 1) {
      return;
    }

    setState(() {
      _currentQuestionIndex++;
      _answered = false;
      _selectedAnswer = null;

      _shuffledAnswers = List.of(_currentQuestion.answers);
      _shuffledAnswers.shuffle();
    });
  }

  //метод сохранения результатов тестирования.
  //Метод обновляет общую статистику и список правильных ответов.
  Future<void> _saveResults() async {
    final user = await _userStorage.getUser(widget.userId);

    if (user == null) {
      throw Exception('Пользователь не найден');
    }

    if (widget.periodicMode) {
      //Периодические результаты будут сохраняться отдельно
      return;
    }

    user['total_tests']++;
    user['total_questions'] += widget.questions.length;
    user['total_correct'] += _correctAnswers;
    user['total_wrong'] += _wrongAnswers;

    final topics = user['topics'] as Map<String, dynamic>;
    final topic = topics[widget.test.idDB] as Map<String, dynamic>;
    final questionStats = topic['question_stats'] as List;

    for (final questionId in _correctQuestionIds) {
      if (!questionStats.contains(questionId)) {
        questionStats.add(questionId);
      }
    }

    await _userStorage.saveUser(widget.userId, user);
  }

  Future<void> _savePeriodicResult() async {
    final user = await _userStorage.getUser(widget.userId);

    if (user == null) {
      throw Exception('Пользователь не найден');
    }

    final now = DateTime.now();

    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final results = user['periodic_results'] as Map<String, dynamic>? ?? {};

    final dayResult = results[date] as Map<String, dynamic>? ?? {};

    final testResult =
        dayResult[widget.test.idDB] as Map<String, dynamic>? ?? {};

    final questions = testResult['questions'] as Map<String, dynamic>? ?? {};

    if (_selectedAnswer!.correct) {
      final topics = user['topics'] as Map<String, dynamic>? ?? {};

      final topic =
          topics[widget.test.idDB] as Map<String, dynamic>? ??
          {'question_stats': <int>[]};

      final questionStats = topic['question_stats'] as List? ?? [];

      topic['question_stats'] = questionStats;
      topics[widget.test.idDB] = topic;
      user['topics'] = topics;

      if (!questionStats.contains(_currentQuestion.id)) {
        questionStats.add(_currentQuestion.id);
      }
    }

    questions[_currentQuestion.id.toString()] = {
      'status': _selectedAnswer!.correct ? 'correct' : 'wrong',
      'answered_at': now.toIso8601String(),
    };

    testResult['questions'] = questions;
    dayResult[widget.test.idDB] = testResult;

    results[date] = dayResult;
    user['periodic_results'] = results;

    await _userStorage.saveUser(widget.userId, user);
  }

  //_finishQuiz - метод завершения тестирования.
  Future<void> _finishQuiz() async {
    //При успешном сохранении повторный запуск будет заблокирован.
    if (_isFinished) return;

    setState(() {
      _isFinished = true;
    });

    try {
      if (widget.periodicMode) {
        await _savePeriodicResult();
      } else {
        await _saveResults();
      }

      if (!mounted) return;

      // ScaffoldMessenger.of(context)
      //     .showSnackBar(const SnackBar(content: Text('Результаты сохранены')));

      /* Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => StatisticsPage(
            totalQuestions: widget.questions.length,
            correctAnswers: _correctAnswers,
            wrongAnswers: _wrongAnswers,
          ),
        ),
      ); */
      Navigator.of(context).pop();
    } catch (e) {
      //При ошибке сохранения пользователь сможет повторить попытку.
      _isFinished = false;

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка сохранения результатов: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.test.title)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _answered && !_isFinished
                  ? _currentQuestionIndex < widget.questions.length - 1
                        ? _nextQuestion
                        : _finishQuiz
                  : null,
              child: const Text('Следующий вопрос'),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Вопрос ${_currentQuestionIndex + 1} из ${widget.questions.length}',
            ),
            Text('Правильно: $_correctAnswers'),
            Text('Неправильно: $_wrongAnswers'),

            const SizedBox(height: 16),

            Text(
              _currentQuestion.question,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _shuffledAnswers.length,
                itemBuilder: (context, index) {
                  final answer = _shuffledAnswers[index];

                  return Card(
                    child: ListTile(
                      title: Text(answer.text),

                      // - Правильный ответ станет зелёным.
                      // - Выбранный неправильный ответ станет красным.
                      // - Остальные ответы сохранят обычный цвет.
                      tileColor: _answered
                          ? answer.correct
                                ? Colors.green.shade100
                                : _selectedAnswer == answer
                                ? Colors.red.shade100
                                : null
                          : null,

                      //Теперь нажатие на вариант вызывает проверку ответа.
                      onTap: _answered
                          ? null
                          : () {
                              _checkAnswer(answer);
                            },
                    ),
                  );
                },
              ),
            ),
            //Добавим кнопку перехода к следующему вопросу.
            // const SizedBox(height: 16),
            // ElevatedButton(
            //   onPressed: _answered && !_isFinished
            //       ? _currentQuestionIndex < widget.questions.length - 1
            //             ? _nextQuestion
            //             : _finishQuiz
            //       : null,
            //   child: const Text('Следующий вопрос'),
            // ),
          ],
        ),
      ),
    );
  }
}
