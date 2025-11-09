import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(initSettings);
  }

  // Schedules a daily reminder at a specific time
  Future<void> scheduleDailyReminder(
    String habitId,
    String title,
    String body, {
    required int hour,
    required int minute,
  }) async {
    final androidDetails = const AndroidNotificationDetails(
      'habit_reminder_channel',
      'Habit Reminders',
      channelDescription: 'Daily habit reminder notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    final details = NotificationDetails(android: androidDetails);

    final scheduledTime = tz.TZDateTime.now(tz.local).add(
      Duration(
        hours: hour - tz.TZDateTime.now(tz.local).hour,
        minutes: minute - tz.TZDateTime.now(tz.local).minute,
      ),
    );

    await _notificationsPlugin.zonedSchedule(
      habitId.hashCode,
      title,
      body,
      scheduledTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Cancels a reminder for a habit
  Future<void> cancelReminder(String habitId) async {
    await _notificationsPlugin.cancel(habitId.hashCode);
  }
}
