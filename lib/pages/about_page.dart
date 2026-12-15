import 'package:flutter/material.dart';

import '../core/version/app_version.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('О программе')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Вопросник',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Версия: ${AppVersion.version}'),
            Text('Сборка: ${AppVersion.buildNumber}'),
            Text('Дата сборки: ${AppVersion.buildDate}'),
            Text('Время сборки: ${AppVersion.buildTime}'),
          ],
        ),
      ),
    );
  }
}
