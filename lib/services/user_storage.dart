import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class UserStorage {
  Future<Directory> getUsersDirectory() async {
    final documents = await getApplicationDocumentsDirectory();

    final directory = Directory('${documents.path}/tests/user');

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    return directory;
  }

  Future<Map<String, dynamic>?> getUser(String userId) async {
    final directory = await getUsersDirectory();

    //final documents = await getApplicationDocumentsDirectory();
    //final directory = Directory('${documents.path}/tests/user');

    final file = File('${directory.path}/$userId.json');

    if (!await file.exists()) {
      return null;
    }

    final content = await file.readAsString();
    final json = jsonDecode(content);

    if (json is! Map<String, dynamic>) {
      throw const FormatException('Некоторая структура данных пользователя');
    }

    return json;
  }

  Future<Map<String, dynamic>> createUser(String userId) async {
    final directory = await getUsersDirectory();
    //final documents = await getApplicationDocumentsDirectory();
    //final directory = Directory('${documents.path}/tests/user');

    final file = File('${directory.path}/$userId.json');

    if (await file.exists()) {
      throw const FormatException('Пользователь не существует');
    }

    final user = <String, dynamic>{
      'name': userId,
      'total_tests': 0,
      'total_questions': 0,
      'total_correct': 0,
      'total_wrong': 0,
      'questions_per_session': 10,
      'topics': <String, dynamic>{},
      'periodic_testing': <String,dynamic>{
        'enabled':false,
      },
      'periodic_results':<String,dynamic>{},
    };

    await file.writeAsString(const JsonEncoder.withIndent(' ').convert(user));

    return user;
  }

  Future<void> saveUser(String userId, Map<String, dynamic> user) async {
    final directory = await getUsersDirectory();
    final file = File('${directory.path}/$userId.json');

    await file.writeAsString(
      const JsonEncoder.withIndent(' ').convert(user),
    );
  }
}
