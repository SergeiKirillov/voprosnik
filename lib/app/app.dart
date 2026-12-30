import 'dart:async';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
//import 'package:voprosnik/pages/periodic_testing_settings_page.dart';
//import 'package:voprosnik/models/question.dart';

import '../pages/about_page.dart';
import '../pages/quiz_page.dart';
//import '../pages/login_page.dart';
import '../services/test_storage.dart';
import '../models/test_file.dart';
import '../services/auth_storage.dart';
import '../services/user_storage.dart';
import '../services/notification_service.dart';
import '../pages/periodic_testing_settings_page.dart';

class VoprosnikApp extends StatelessWidget {
  final NotificationService notificationService;

  const VoprosnikApp({super.key, required this.notificationService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Вопросник',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: HomePage(
        notificationService: notificationService,
      ), //Это передаст сервис уведомлений в HomePage.
    );
  }
}

class HomePage extends StatefulWidget {
  final NotificationService notificationService;

  const HomePage({super.key, required this.notificationService});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TestStorage _storage = TestStorage();
  final AuthStorage _authStorage = AuthStorage();
  final UserStorage _userStorage = UserStorage();
  final TextEditingController _userController = TextEditingController();

  String? _userId;
  bool _authLoading = true;
  List<TestFile> _tests = [];
  bool _loading = true;
  StreamSubscription<String?>? _notificationSubscription;

  @override
  void initState() {
    super.initState();
    _notificationSubscription = widget.notificationService.notificationTapStream
        .listen((payload) {
          if (payload == null) return;

          debugPrint('Получено уведомление: $payload');
        });
    final initialPayload =
        widget.notificationService.initialNotificationPayload;
    if (initialPayload != null) {
      debugPrint('Запуск через уведомление: $initialPayload');
      widget.notificationService.initialNotificationPayload = null;
    }
    _loadTests();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final userId = await _authStorage.getUserId();

      if (userId != null) {
        final user = await _userStorage.getUser(userId);

        if (user != null) {
          _userId = userId;
        } else {
          await _authStorage.clearSession();
        }
      }
    } catch (e) {
      debugPrint('Ошибка восстановлнии сессии: $e');
    }

    if (!mounted) return;

    setState(() {
      _authLoading = false;
    });
  }

  /*  Future<void> _startTest(TestFile test) async {
    final userId = _userId;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала войдите в учётную запись')),
      );
      return;
    }

    try {
      final user = await _userStorage.getUser(userId);

      if (user == null) {
        throw const FormatException('Пользователь не найден');
      }

      final questions = await _storage.getQuestions(test);
      final topics = user['topics'] as Map<String, dynamic>;

      if (topics[test.idDB] == null) {
        topics[test.idDB] = <String, dynamic>{'question_stats': <int>[]};

        await _userStorage.saveUser(userId, user);
      }

      final topic = topics[test.idDB] as Map<String, dynamic>;
      final questionStats = topic['question_stats'] as List;

      final availableQuestions = questions
          .where((question) => !questionStats.contains(question.id))
          .toList();

      if (availableQuestions.isEmpty) {
        throw const FormatException('Нет доступных вопросов для тестирования');
      }

      final questionsPerSession = user['questions_per_session'] as int;

      availableQuestions.shuffle();

      final selectedQuestions = availableQuestions
          .take(questionsPerSession)
          .toList();

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => QuizPage(
            test: test,
            questions: selectedQuestions,
            userId: userId,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка запуска теста: $e')));
    }
  }
 */
  Future<void> _login() async {
    final userId = _userController.text.trim();

    if (userId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Введите табельный номер')));
      return;
    }

    try {
      // var user = await _userStorage.getUser(userId);

      // if (user == null) {
      //   user = await _userStorage.createUser(userId);
      // }

      if (await _userStorage.getUser(userId) == null) {
        await _userStorage.createUser(userId);
      }

      await _authStorage.saveUserId(userId);

      if (!mounted) return;

      setState(() {
        _userId = userId;
        _userController.clear();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка авторизации: $e')));
    }
  }

  Future<void> _loadTests() async {
    final tests = await _storage.getTests();

    if (!mounted) return;

    setState(() {
      _tests = tests;
      _loading = false;
    });
  }

  Future<void> _importTest() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (files.isEmpty || files.first.path == null) {
      return;
    }

    final filePath = files.first.path!;

    try {
      await _storage.importTestFile(filePath);

      await _loadTests();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Тест успешно импортирован')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка импорта: $e')));
    }
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel(); //отмену подписки при закрытии HomePage
    _userController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Вопросник'),
        actions: [
          IconButton(
            onPressed: _loadTests,
            icon: const Icon(Icons.refresh),
            tooltip: 'Обновить список',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'import') {
                _importTest();
              }

              if (value == 'periodic') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PeriodicTestingSettingsPage(
                      userId: _userId!,
                      notificationService: widget.notificationService,
                    ),
                  ),
                );
              }

              if (value == 'about') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutPage()),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'import',
                child: Text('Импортировать тест'),
              ),
              if (_userId != null)
                const PopupMenuItem(
                  value: 'periodic',
                  child: Text('Периодическое тестирование'),
                ),
              const PopupMenuItem(value: 'about', child: Text('O программе')),
            ],
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  /*   Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_tests.isEmpty) {
      return const Center(child: Text('Файлы тестов не найдены'));
    }

    return ListView.builder(
      itemCount: _tests.length,
      itemBuilder: (context, index) {
        final test = _tests[index];

        return ListTile(
          leading: const Icon(Icons.folder_copy_outlined),
          title: Text(test.title),
          subtitle: Text(test.description),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            //Переход к тесту
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LoginPage(test: test)),
            );
          },
        );
      },
    );
  } */

  Widget _buildBody() {
    return Column(
      children: [
        _buildAuthPanel(),
        Expanded(
          child: _loading
              ? const Center(child: Text('Файлы тестов не найдены'))
              : ListView.builder(
                  itemCount: _tests.length,
                  itemBuilder: (context, index) {
                    final test = _tests[index];

                    return ListTile(
                      leading: const Icon(Icons.folder_copy_outlined),
                      title: Text(test.title),
                      subtitle: Text(test.description),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        //Переход к тесту доводим следующим шагом
                        _startTest(test);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAuthPanel() {
    if (_authLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: CircularProgressIndicator(),
      );
    }

    if (_userId != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(child: Text('Здравствуйте, $_userId')),
            TextButton(onPressed: _logout, child: const Text('Выйти')),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _userController,
              decoration: const InputDecoration(labelText: 'Табельный номер'),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(onPressed: _login, child: const Text('Войти')),
        ],
      ),
    );
  }

  Future<void> _startTest(TestFile test) async {
    final userId = _userId;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала войдите в учётную запись')),
      );
      return;
    }

    try {
      final user = await _userStorage.getUser(userId);

      if (user == null) {
        throw const FormatException('Пользователь не найден');
      }

      final questions = await _storage.getQuestions(test);
      final topics = user['topics'] as Map<String, dynamic>;

      if (topics[test.idDB] == null) {
        topics[test.idDB] = <String, dynamic>{'question_stats': <int>[]};

        await _userStorage.saveUser((userId), user);
      }

      final topic = topics[test.idDB] as Map<String, dynamic>;
      final questionStats = topic['question_stats'] as List;

      final availableQuestions = questions
          .where((question) => !questionStats.contains(question.id))
          .toList();

      if (availableQuestions.isEmpty) {
        throw const FormatException('Нет долступных вопросов для тестирования');
      }

      final questionsPerSession = user['questions_per_session'] as int;

      availableQuestions.shuffle();

      final selectedQuestions = availableQuestions
          .take(questionsPerSession)
          .toList();

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => QuizPage(
            test: test,
            questions: selectedQuestions,
            userId: userId,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка запуска теста: $e')));
    }
  }

  Future<void> _logout() async {
    await _authStorage.clearSession();

    if (!mounted) return;

    setState(() {
      _userId = null;
    });
  }
}
