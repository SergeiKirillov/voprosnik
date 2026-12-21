import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/test_file.dart';
import '../models/question.dart';

/* 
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
*/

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

        final idDB = json['idDB'];
        //Проверка на совпадение имени файла и поля idDB в переменной
        if (idDB is! String) {
          continue;
        }
        if (file.uri.pathSegments.last != '$idDB.json') {
          continue;
        }
        final version = json['version'];
        final title = json['title'];
        final description = json['description'];
        final questions = json['questions'];

        //Пропускает файлы с ошибками.
        if (idDB is! String ||
            version is! String ||
            title is! String ||
            description is! String ||
            questions is! List) {
          continue;
        }

        tests.add(
          TestFile(
            idDB: idDB,
            version: version,
            title: title,
            description: description,
            questionCount: questions.length,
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

  Future<List<Question>> getQuestions(TestFile test) async {
    final directory = await getTestsDirectory();

    final file = File('${directory.path}/${test.idDB}.json');

    if (!await file.exists()) {
      throw const FormatException('Файл тестового задания не найден');
    }

    final content = await file.readAsString();
    final json = jsonDecode(content);

    if (json is! Map<String, dynamic>) {
      throw const FormatException('Некорректная структура текстового задания');
    }

    final questionsJson = json['question'];

    if (questionsJson is! List) {
      throw const FormatException('Список вопросов не найден');
    }

    return questionsJson
        .map((question) => Question.fromJson(question))
        .toList();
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

    for (final question in questions) {
      if (question is! Map<String, dynamic>) {
        throw const FormatException('Неверная структура вопроса');
      }

      final id = question['id'];
      final text = question['question'];
      final answers = question['answers'];

      if (id is! int ||
          text is! String ||
          text.trim().isEmpty ||
          answers is! List ||
          answers.length < 2) {
        throw const FormatException('Некоректные данные вопроса');
      }

      for (final answer in answers) {
        if (answer is! Map<String, dynamic>) {
          throw const FormatException('Неверная структура ответа');
        }

        final answerText = answer['text'];
        final correct = answer['correct'];

        if (answerText is! String ||
            answerText.trim().isEmpty ||
            correct is! bool) {
          throw const FormatException('Некоректные данные ответа');
        }
      }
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
