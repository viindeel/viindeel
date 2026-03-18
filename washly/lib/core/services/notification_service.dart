import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Service responsible for scheduling and showing local push notifications.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // Notification channel IDs
  static const String _channelId = 'washly_channel';
  static const String _channelName = 'Washly';
  static const String _channelDescription =
      'Notificaciones de días recomendados para lavar tu coche';

  // Notification IDs
  static const int _goodDayNotifId = 1;
  static const int _rainWarningNotifId = 2;

  /// Initializes the notification plugin. Must be called before any other method.
  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
  }

  void _onNotificationTap(NotificationResponse response) {
    // Notification tap callback – can be extended to navigate in-app.
  }

  /// Shows an immediate notification informing the user it's a good day to wash.
  Future<void> showGoodDayNotification() async {
    await _notifications.show(
      _goodDayNotifId,
      '🚗 ¡Buen día para lavar tu coche!',
      'Las condiciones meteorológicas son favorables hoy. ¡Aprovecha!',
      _buildDetails(),
    );
  }

  /// Shows an immediate notification warning about incoming rain after a recent wash.
  Future<void> showRainWarningNotification() async {
    await _notifications.show(
      _rainWarningNotifId,
      '🌧️ Se acerca la lluvia',
      'Lavaste tu coche recientemente y se espera lluvia en las próximas 24 h.',
      _buildDetails(),
    );
  }

  /// Schedules a daily morning check notification at [hour]:[minute].
  Future<void> scheduleDailyCheck({int hour = 9, int minute = 0}) async {
    await _notifications.zonedSchedule(
      _goodDayNotifId,
      '🚗 Washly – Comprueba el pronóstico',
      '¿Es hoy un buen día para lavar tu coche? Abre la app para verlo.',
      _nextInstanceOfTime(hour, minute),
      _buildDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Cancels all pending notifications.
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  /// Cancels a specific notification by [id].
  Future<void> cancel(int id) async {
    await _notifications.cancel(id);
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  NotificationDetails _buildDetails() {
    const android = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    return const NotificationDetails(android: android, iOS: ios);
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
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
    return scheduled;
  }
}
