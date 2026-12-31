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
  //настройку дней недели.
  final List<String> _weekdays = [
    'Понедельник',
    'Вторник',
    'Среда',
    'Четверг',
    'Пятница',
    'Суббота',
    'Воскресенье',
  ];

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
  Widget _buildTestSelector() {
    final selectedTestId = _settings['test_id'] as String?;

    final hasSelectedTest = _tests.any((test) => test.idDB == selectedTestId);

    return DropdownButtonFormField<String>(
      initialValue: hasSelectedTest ? selectedTestId : null,
      decoration: const InputDecoration(
        labelText: 'Выберите тест',
        border: OutlineInputBorder(),
      ),
      items: _tests.map((test) {
        return DropdownMenuItem<String>(
          value: test.idDB,
          child: Text(test.title),
        );
      }).toList(),
      onChanged: _tests.isEmpty
          ? null
          : (value) {
              setState(() {
                _settings['test_id'] = value;
              });
            },
    );
  }

  //выбор дней недели.
  Widget _buildWeekdaySelector() {
    final selectedDays = List<int>.from(_settings['weekdays'] ?? []);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Дни текстирования'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: List.generate(7, (index) {
            final day = index + 1;

            return FilterChip(
              label: Text(_weekdays[index]),
              selected: selectedDays.contains(day),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    selectedDays.add(day);
                  } else {
                    selectedDays.remove(day);
                  }

                  _settings['weekdays'] = selectedDays;
                });
              },
            );
          }),
        ),
      ],
    );
  }

  Future<void> _selectStartTime() async {
    final currentTime = _settings['start_time'] as String? ?? '08:00';
    final parts = currentTime.split(':');

    final initialTime = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (selectedTime == null || !mounted) return;

    setState(() {
      _settings['start_time']='${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2,'0')}'
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Периодическое тестирование')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          //: Center(child: Text('Пользователь: ${widget.userId}')),
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTestSelector(),
                  const SizedBox(height: 16),
                  _buildWeekdaySelector(),
                ],
              ),
            ),
    );
  }
}
