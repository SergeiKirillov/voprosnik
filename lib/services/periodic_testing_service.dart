import 'notification_service.dart';
import 'test_storage.dart';
import 'user_storage.dart';
import '../models/test_file.dart';
import '../models/question.dart';

class PeriodicTestingService {
  final NotificationService _notificationService;
  final TestStorage _testStorage;
  final UserStorage _userStorage;

  PeriodicTestingService({
    //required NotificationService notificationService,
    required this._notificationService,
    TestStorage? testStorage,
    UserStorage? userStorage,
  }) : //_notificationService = notificationService,
       _testStorage = testStorage ?? TestStorage(),
       _userStorage = userStorage ?? UserStorage();

  //метод чтения настроек
  Future<Map<String, dynamic>> getSettings(String userId) async {
    final user = await _userStorage.getUser(userId);

    if (user == null) {
      throw Exception('Пользователь не найден');
    }

    final settings = user['periodic_testing'];

    if (settings == null) {
      return {'enabled': false};
    }

    if (settings is! Map<String, dynamic>) {
      throw const FormatException('Некоректные настройки тестирования');
    }

    return settings;
  }

  //метод сохранения настроек.
  //Метод сохраняет настройки в JSON пользователя.

  Future<void> saveSettings(
    String userId,
    Map<String, dynamic> settings,
  ) async {
    final user = await _userStorage.getUser(userId);

    if (user == null) {
      throw Exception('Пользователь не найден');
    }

    //user['periodic_testing'] = settings; //сохранение настроек.

    if (settings['enabled'] == true) {
      final testId = settings['test_id'] as String?;

      if (testId == null || await getTest(testId) == null) {
        throw Exception('Выбранный тест не найден');
      }

      final weekdays = settings['weekdays'];

      if (weekdays is! List ||
          weekdays.isEmpty ||
          weekdays.any((day) => day is! int || day < 1 || day > 7)) {
        throw Exception('Некорректные дни тестирования');
      }

      final startTime = settings['start_time'];
      final endTime = settings['end_time'];

      final timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

      if (startTime is! String ||
          endTime is! String ||
          !timePattern.hasMatch(startTime) ||
          !timePattern.hasMatch(endTime) ||
          startTime.compareTo(endTime) >= 0) {
        throw Exception('Некорректное время тестирования');
      }

      //проверку интервала.
      final interval = settings['interval_minutes'];
      const allowedIntervals = [15, 30, 60, 90, 120];

      if (interval is! int || !allowedIntervals.contains(interval)) {
        throw Exception('Некорректный интервал тестирования');
      }
    }

    user['periodic_testing'] = settings;

    await _userStorage.saveUser(userId, user);
  }

  ///TestStorage уже содержит метод getTests(). Он возвращает список импортированных тестов. Используем его через PeriodicTestingService. Это сохранит единый доступ к данным.
  Future<List<TestFile>> getTests() async {
    return _testStorage.getTests();
  }

  ///Добавим проверку существования теста. Это нужно для обработки удалённого файла.
  Future<TestFile?> getTest(String testId) async {
    final tests = await _testStorage.getTests();

    for (final test in tests) {
      if (test.idDB == testId) {
        return test;
      }
    }

    return null;
  }

  ///Получение вопросов выбранного теста
  Future<List<Question>> getQuestions(String testId) async {
    final test = await getTest(testId);

    if (test == null) {
      throw Exception('Выбранный тест не найден');
    }

    return _testStorage.getQuestions(test);
  }

  ///Добавим метод выбора доступных вопросов.
  Future<List<Question>> getAvailableQuestions(
    String userId,
    String testId,
  ) async {
    final user = await _userStorage.getUser(userId);

    if (user == null) {
      throw Exception('Пользователь не найден');
    }

    final questions = await getQuestions(testId);

    final topics = user['topics'] as Map<String, dynamic>? ?? {};
    final topic = topics[testId] as Map<String, dynamic>?;
    final questionStats = topic?['question_stats'] as List? ?? [];

    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final results = user['periodic_results'] as Map<String, dynamic>? ?? {};
    final dayResult = results[date] as Map<String, dynamic>? ?? {};
    final testResult = dayResult[testId] as Map<String, dynamic>? ?? {};
    final todayQuestions =
        testResult['questions'] as Map<String, dynamic>? ?? {};

    final availableQuestions = questions
        .where(
          (question) =>
              //Теперь метод исключает правильные ответы и вопросы, уже показанные сегодня.
              !questionStats.contains(question.id) &&
              !todayQuestions.containsKey(question.id.toString()),
        )
        .toList();

    availableQuestions.shuffle();
    return availableQuestions;
  }
}
