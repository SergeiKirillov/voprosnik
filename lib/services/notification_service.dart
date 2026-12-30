import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
//import 'package:flutter_timezone/timezone_info.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'dart:io';
import 'dart:async';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  final StreamController<String?> _notificationTapController =
      StreamController<String?>.broadcast();
  Stream<String?> get notificationTapStream =>
      _notificationTapController.stream;
  String? initialNotificationPayload; //Это поле сохранит данные уведомления при холодном запуске приложения.

  Future<void> initialize() async {
    await initializeTimezone();

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      linux: LinuxInitializationSettings(
        defaultActionName: 'Open notification',
      ),
    );

    //await _plugin.initialize(settings: settings);
    //подключим обработчик нажатия на уведомление.
    //Обработчик передаёт содержимое payload через созданный поток.
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        _notificationTapController.add(response.payload);
      },
    );

    if (Platform.isAndroid) {
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();

      //Код проверяет запуск приложения через уведомление. Он сохраняет payload для дальнейшей обработки.
      if (launchDetails?.didNotificationLaunchApp ?? false) {
        initialNotificationPayload =
            launchDetails?.notificationResponse?.payload;
      }
    }
  }

  //запрос разрешения на уведомления для Android 13 и новее.
  Future<bool> requestNotificationsPermission() async {
    if (!Platform.isAndroid) return false;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    return await android?.requestNotificationsPermission() ?? false;
  }

  //проверка разрешения на точные будильники Android.
  Future<bool> requestExactAlarmsPermission() async {
    if (!Platform.isAndroid) return false;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    return await android?.requestExactAlarmsPermission() ?? false;
  }

  //Добавим определение часового пояса в сервис.
  Future<void> initializeTimezone() async {
    tz_data.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
  }

  //метод для одного уведомления.
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required String payload,
  }) async {
    if (!Platform.isAndroid) return;

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledTime, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'periodic_testing',
          'Периодическое тестирование',
          channelDescription: 'Уведомления с вопросами',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
    );
  }

  //отмену одного уведомления.
  //Этот метод пригодится при изменении расписания и отключении тестирования.
  Future<void> cancelNotification(int id) async {
    if (!Platform.isAndroid) return;

    await _plugin.cancel(id: id);
  }

  //Добавим отмену всех уведомлений периодического тестирования.
  Future<void> cancelAllNotifications() async {
    if (!Platform.isAndroid) return;

    await _plugin.cancelAll();
  }
}
