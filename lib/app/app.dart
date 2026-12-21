import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../pages/about_page.dart';
import '../pages/login_page.dart';
import '../services/test_storage.dart';
import '../models/test_file.dart';

class VoprosnikApp extends StatelessWidget {
  const VoprosnikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Вопросник',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TestStorage _storage = TestStorage();

  List<TestFile> _tests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTests();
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
              const PopupMenuItem(value: 'about', child: Text('O программе')),
            ],
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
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
  }
}
