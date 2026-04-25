import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);

    await _plugin.initialize(settings);
  }

  // Günlük tekrarlayan bildirim kur
  Future<void> scheduleMedicationReminder({
    required int id,
    required String medicationName,
    required String dosage,
    required String time, // "08:00" formatında
  }) async {
    final parts  = time.split(':');
    final hour   = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    final now     = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
  id,
  'İlaç Vakti',
  '$medicationName — $dosage',
  scheduled,
  const NotificationDetails(
    android: AndroidNotificationDetails(
      'medisync_channel',
      'MediSync Hatırlatıcılar',
      channelDescription: 'İlaç hatırlatıcı bildirimleri',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    ),
  ),
  androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
  matchDateTimeComponents: DateTimeComponents.time,
);
  }

  // Belirli bir ilacın bildirimlerini iptal et
  Future<void> cancelMedicationReminders(List<int> ids) async {
    for (final id in ids) {
      await _plugin.cancel(id);
    }
  }

  // Tüm bildirimleri iptal et
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}