import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Handles scheduling daily attendance reminder notifications.
/// Sends an OS-level push notification at 8:00 PM every day except Sunday.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Initialize the notification plugin and schedule daily reminders.
  static Future<void> init() async {
    // Skip on Web and non-Android platforms
    if (kIsWeb || !Platform.isAndroid) return;

    // Initialize timezone data
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);

    // Request notification permission (Android 13+)
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Schedule reminders for Mon–Sat at 8 PM
    await _scheduleDailyReminders();
  }

  /// Schedule a notification at 8 PM for each day Monday through Saturday.
  static Future<void> _scheduleDailyReminders() async {
    // Cancel any existing scheduled notifications first
    await _plugin.cancelAll();

    const androidDetails = AndroidNotificationDetails(
      'dbs_attendance_reminder',
      'Attendance Reminder',
      channelDescription: 'Daily reminder to update your attendance',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/launcher_icon',
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    // Monday = 1, Tuesday = 2, ..., Saturday = 6 (Sunday = 7 excluded)
    for (int dayOfWeek = 1; dayOfWeek <= 6; dayOfWeek++) {
      await _plugin.zonedSchedule(
        dayOfWeek, // unique id per day-of-week
        'Dead Bunkers Society',
        'You have not updated your attendance',
        _nextInstanceOfTime(dayOfWeek, 20, 0), // 8:00 PM
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  /// Compute the next instance of [hour]:[minute] on the given [dayOfWeek].
  /// dayOfWeek: 1=Monday, 2=Tuesday, ..., 7=Sunday (ISO 8601).
  static tz.TZDateTime _nextInstanceOfTime(
      int dayOfWeek, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    // Start from today
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day,
        hour, minute);

    // Find the next occurrence of the target day of week
    while (scheduled.weekday != dayOfWeek) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    // If that time has already passed today, move to next week
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 7));
    }

    return scheduled;
  }
}
