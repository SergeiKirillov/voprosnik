import 'dart:io';

import 'package:flutter/material.dart';
//import 'package:flutter_local_notifications/flutter_local_notifications.dart';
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
      _settings['start_time'] =
          '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
    });
  }

  //Добавим отображение времени начала.
  Widget _buildStartTimeSelector() {
    final startTime = _settings['start_time'] as String? ?? '08:00';

    return ListTile(
      title: const Text('Время начала'),
      subtitle: Text(startTime),
      trailing: const Icon(Icons.access_time),
      onTap: _selectStartTime,
    );
  }

  //Добавим выбор времени окончания тестирования.
  Future<void> _selectEndTime() async {
    final currentTime = _settings['end_time'] as String? ?? '17:00';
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
      _settings['end_time'] =
          '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
    });
  }

  Widget _buildEndTimeSelector() {
    final endTime = _settings['end_time'] as String? ?? '17:00';

    return ListTile(
      title: const Text('Время окончания'),
      subtitle: Text(endTime),
      trailing: const Icon(Icons.access_time),
      onTap: _selectEndTime,
    );
  }

  //Добавим выбор интервала между вопросами.
  Widget _buildIntervalSelector() {
    final interval = _settings['interval_minutes'] as int? ?? 60;

    const intervals = [15, 30, 60, 90, 120];

    return DropdownButtonFormField<int>(
      initialValue: intervals.contains(interval) ? interval : 60,
      decoration: const InputDecoration(
        labelText: 'Интервал между вопросами',
        border: OutlineInputBorder(),
      ),
      items: intervals.map((minutes) {
        return DropdownMenuItem<int>(
          value: minutes,
          child: Text('$minutes минут'),
        );
      }).toList(),
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          _settings['interval_minutes'] = value;
        });
      },
    );
  }

  //Добавим переключатель периодического тестирования.
  Widget _buildEnabledSwitch() {
    final enabled = _settings['enabled'] as bool? ?? false;

    return SwitchListTile(
      title: const Text('Включить периодическое тестирование'),
      value: enabled,
      onChanged: (value) {
        setState(() {
          _settings['enabled'] = value;
        });
      },
    );
  }

  //Добавим сохранение настроек.
  Future<void> _saveSettings() async {
    if (_settings['enabled'] == true) {
      if (_settings['test_id'] == null) {
        _showMessage('Выберите тест');
        return;
      }

      if ((_settings['weekdays'] as List?)?.isEmpty ?? true) {
        _showMessage('Выберите дни тестирования');
        return;
      }

      final startTime = _settings['start_time'] as String? ?? '08:00';
      final endTime = _settings['end_time'] as String? ?? '17:00';

      if (startTime.compareTo(endTime) >= 0) {
        _showMessage('Время окончания должно быть позже начала');
        return;
      }
    }

    try {
      //запрос разрешений Android.
      if (_settings['enabled'] == true && Platform.isAndroid) {
        final notificationsAllowed = await widget.notificationService
            .requestNotificationsPermission();

        if (!notificationsAllowed) {
          _showMessage('Разрешите показ уведомлений');
          return;
        }

        final exactAlarmsAllowed = await widget.notificationService
            .requestExactAlarmsPermission();
        if (!exactAlarmsAllowed) {
          _showMessage('Разрешите точные будильники');
          return;
        }
      }

      await _periodicTestingService.saveSettings(widget.userId, _settings);

      if (!mounted) return;

      _showMessage('Настройки сохранены');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Ошибка сохранения: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
                  _buildWeekdaySelector(), //Добавим выбор дней на страницу.
                  const SizedBox(height: 8),
                  _buildStartTimeSelector(), //Добавим время начала на страницу.
                  const SizedBox(height: 8),
                  _buildEndTimeSelector(), //Добавим время окончания на страницу.
                  const SizedBox(height: 16),
                  _buildIntervalSelector(), //Добавим интервал на страницу.
                  const SizedBox(height: 8),
                  _buildEnabledSwitch(), //Добавим переключатель на страницу.
                  const SizedBox(height: 16),
                  //Добавим кнопку сохранения настроек.
                  ElevatedButton.icon(
                    onPressed: _saveSettings,
                    icon: const Icon(Icons.save),
                    label: const Text('Сохранить настройки'),
                  ),
                ],
              ),
            ),
    );
  }
}
