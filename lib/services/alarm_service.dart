import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class AlarmService {
  AlarmService._();

  static final AlarmService instance = AlarmService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;

    tz_data.initializeTimeZones();
    try {
      final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
    }

    const AndroidInitializationSettings android =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    await _plugin.initialize(
      settings: const InitializationSettings(android: android),
    );

    _ready = true;
  }

  Future<void> requestPermissions() async {
    try {
      await Permission.notification.request();
      await Permission.scheduleExactAlarm.request();
    } catch (_) {
      // رفض الإذن مايوقفش باقي التطبيق
    }
  }

  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime when,
  }) async {
    await init();

    final tz.TZDateTime target = tz.TZDateTime.from(when, tz.local);

    if (target.isBefore(tz.TZDateTime.now(tz.local))) return;

    const AndroidNotificationDetails details = AndroidNotificationDetails(
      'sabeeli_alarms',
      'Sabeeli alarms',
      channelDescription: 'Prayer, study and task alarms',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
    );

    Future<void> send(AndroidScheduleMode mode) => _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: target,
          notificationDetails: const NotificationDetails(android: details),
          androidScheduleMode: mode,
        );

    try {
      await send(AndroidScheduleMode.exactAllowWhileIdle);
    } catch (_) {
      // لو المنبه الدقيق مرفوض، نجدول تنبيه تقريبي
      await send(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  /// يلغي التنبيهات اللي لسه ماظهرتش بس
  Future<void> cancelPending(bool Function(int id) test) async {
    await init();
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (test(request.id)) await _plugin.cancel(id: request.id);
    }
  }

  Future<void> cancel(int id) async {
    await _plugin.cancel(id: id);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
