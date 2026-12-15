import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/version/app_version.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('О программе')),
      body: Center(
        /*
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
        */
        child: FutureBuilder<PackageInfo>(
          future: AppVersion.info,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return const Text('Не удалось получить информацию о программе');
            }
            final info = snapshot.data!;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Вопросник',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text('Версия: ${info.version}'),
                Text('Сборка: ${info.buildNumber}'),
                Text('Дата сборки: ${AppVersion.buildDate}'),
                Text('Время сборки: ${AppVersion.buildTime}'),
              ],
            );
          },
        ),
      ),
    );
  }
}
