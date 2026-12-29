import 'package:flutter/material.dart';

class PeriodicTestingSettingsPage extends StatefulWidget {
  final String userId;

  const PeriodicTestingSettingsPage({super.key, required this.userId});

  @override
  State<PeriodicTestingSettingsPage> createState() =>
      _PeriodicTestingSettingsPageState();
}

class _PeriodicTestingSettingsPageState
    extends State<PeriodicTestingSettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Периодическое тестирование')),
      body: Center(child: Text('Пользователь: ${widget.userId}')),
    );
  }
}
