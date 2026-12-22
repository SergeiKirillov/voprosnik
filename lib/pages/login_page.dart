import 'package:flutter/material.dart';
import 'package:voprosnik/services/user_storage.dart';

//import '../services/test_storage.dart';
import '../models/test_file.dart';

class LoginPage extends StatefulWidget {
  final TestFile test;

  const LoginPage({super.key, required this.test});

  @override
  State<LoginPage> createState() => _LoginPagesState();
}

class _LoginPagesState extends State<LoginPage> {
  final TextEditingController _userController = TextEditingController();
  final UserStorage _userStorage = UserStorage();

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Пользователь ${user['name']} создан.Ешль1973"'),
          ),
        );
      }

      if (!mounted) return;

      debugPrint('Пользователь загружен: ${user['name']}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Пользователь ${user['name']} загружен')),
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
