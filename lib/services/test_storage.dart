import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class TestFile {
  final String fileName;
  final String filePath;
  final String title;
  final String description;

  const TestFile({
    required this.fileName,
    required this.filePath,
    required this.title,
    required this.description,
  });
}

class TestStorage {
  Future<Directory> getTestsDirectory() async {
    final documents = await getApplicationDocumentsDirectory();

    final directory = Directory('${documents.path}/tests');

    //print('каталог тестов: ${directory.path}');

    if (!await directory.exists()) {
      await directory.create(
        recursive: true,
      ); //Создаёт каталог tests, если его нет.
    }
    return directory;
  }

  Future<List<TestFile>> getTests() async {
    final directory = await getTestsDirectory();

    //Находит файлы с расширением .json.
    final files = directory.listSync().whereType<File>().where(
      (file) => file.path.toLowerCase().endsWith('.json'),
    );

    final tests = <TestFile>[];

    for (final file in files) {
      //Читает содержимое файлов.
      try {
        final content = await file.readAsString();

        final json = jsonDecode(content);

        if (json is! Map<String, dynamic>) {
          continue;
        }
        //Получает title и description
        final title = json['title'];
        final description = json['description'];
        final questions = json['questions'];

        //Пропускает файлы с ошибками.
        if (title is! String || description is! String || questions is! List) {
          continue;
        }

        tests.add(
          TestFile(
            fileName: file.uri.pathSegments.last,
            filePath: file.path,
            title: title,
            description: description,
          ),
        );
      } catch (_) {
        continue;
      }
    }
    //Сортирует тесты по названию группы.
    tests.sort((a, b) => a.title.compareTo(b.title));

    return tests;
  }

  Future<void> importTestFile(String sourcePath) async {
    final sourceFile = File(sourcePath);

    final content = await sourceFile.readAsString();
    final json = jsonDecode(content);

    if (json is! Map<String, dynamic>) {
      throw const FormatException('Неверная структура JSON');
    }

    final title = json['title'];
    final description = json['description'];
    final questions = json['questions'];

    if (title is! String ||
        title.trim().isEmpty ||
        description is! String ||
        description.trim().isEmpty ||
        questions is! List ||
        questions.isEmpty) {
      throw const FormatException('Файл не содержит обязательные данные');
    }

    final directory = await getTestsDirectory();

    final fileName = sourceFile.uri.pathSegments.last;

    final destination = File('${directory.path}/$fileName');

    if (await destination.exists()) {
      throw const FormatException('Файл с таким именем уже существует');
    }

    await sourceFile.copy(destination.path);
  }
}
