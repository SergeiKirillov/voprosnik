import 'package:flutter/material.dart';
import 'package:voprosnik/services/notification_service.dart';

import '../services/periodic_testing_service.dart';
import '../models/test_file.dart';

class PeriodicTestingSettingsPage extends StatefulWidget {
  final NotificationService notificationService;
  final String userId;

  const PeriodicTestingSettingsPage({
    super.key,
    required this.userId,
    required this.notificationService,
  });

  @override
  State<PeriodicTestingSettingsPage> createState() =>
      _PeriodicTestingSettingsPageState();
}

class _PeriodicTestingSettingsPageState
    extends State<PeriodicTestingSettingsPage> {
  late final PeriodicTestingService _periodicTestingService;
  Map<String, dynamic> _settings = {'enabled': false};
  bool _loading = true;
  List<TestFile> _tests = [];

  //загрузим настройки текущего пользователя.
  Future<void> _loadSettings() async {
    try {
      final settings = await _periodicTestingService.getSettings(widget.userId);
      final tests = await _periodicTestingService.getTests();

      if (!mounted) return;

      setState(() {
        _settings = settings;
        _loading = false;
        _tests = tests;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Ошибка загрузки настроек: $e')));
    }
  }

  @override
  void initState() {
    super.initState();

    _periodicTestingService = PeriodicTestingService(
      notificationService: widget.notificationService,
    );

    //Запустим загрузку настроек при открытии страницы.
    _loadSettings();
  }

  //Добавим выбор теста для периодического тестирования.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Периодическое тестирование')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(child: Text('Пользователь: ${widget.userId}')),
    );
  }
}
