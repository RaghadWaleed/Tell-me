import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'audio_alert_service.dart';

class InAppAlert {
  final String id;
  final String title;
  final String message;
  final bool isUrgent;
  final DateTime timestamp;

  InAppAlert({
    required this.id,
    required this.title,
    required this.message,
    this.isUrgent = false,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class NotificationAlertService {
  static final NotificationAlertService _instance = NotificationAlertService._internal();
  factory NotificationAlertService() => _instance;
  NotificationAlertService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  // Stream for in-app alert banners
  final StreamController<InAppAlert> _inAppAlertController = StreamController<InAppAlert>.broadcast();
  Stream<InAppAlert> get inAppAlertStream => _inAppAlertController.stream;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const LinuxInitializationSettings linuxSettings =
          LinuxInitializationSettings(defaultActionName: 'Open notification');

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
        linux: linuxSettings,
      );

      await _localNotifications.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('Notification clicked: ${response.payload}');
        },
      );

      // Create Android Notification Channel for Travel Alarms with strong vibration pattern
      final AndroidNotificationChannel channel = AndroidNotificationChannel(
        'tellme_urgent_alarms',
        'Tell Me Urgent Travel Alarms',
        description: 'High-priority sound & repeated vibration travel alerts for bus departure and countdowns',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 400, 150, 400, 150, 600]),
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      _isInitialized = true;
    } catch (e) {
      debugPrint('Local notifications init exception (gracefully handled): $e');
    }
  }

  /// Fire an instant alert: triggers system notification + repeated haptics + in-app banner
  Future<void> triggerAlert({
    required String title,
    required String message,
    bool isUrgent = false,
  }) async {
    // 1. Trigger audio chime & repeated strong vibration across all platforms
    try {
      await AudioAlertService().playAlertChime(isUrgent: isUrgent);
    } catch (_) {}

    // 2. Broadcast in-app alert banner
    _inAppAlertController.add(
      InAppAlert(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        message: message,
        isUrgent: isUrgent,
      ),
    );

    // 3. System notification
    if (_isInitialized) {
      try {
        final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
          'tellme_urgent_alarms',
          'Tell Me Urgent Travel Alarms',
          channelDescription: 'High-priority travel departure alerts',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
          playSound: true,
          enableVibration: true,
          vibrationPattern: isUrgent
              ? Int64List.fromList([0, 400, 150, 400, 150, 600])
              : Int64List.fromList([0, 250, 100, 250]),
          styleInformation: BigTextStyleInformation(message),
        );

        final NotificationDetails platformDetails = NotificationDetails(
          android: androidDetails,
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        );

        await _localNotifications.show(
          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          title: title,
          body: message,
          notificationDetails: platformDetails,
        );
      } catch (e) {
        debugPrint('System notification trigger error: $e');
      }
    }
  }

  /// Schedule offline alarms at 5 minutes, 2 minutes (per Workshop 04 spec), and 0 minutes
  Future<void> scheduleOfflineAlarms({
    required DateTime breakEndTime,
    required bool isArabic,
  }) async {
    if (!_isInitialized) return;

    try {
      await cancelAllScheduledAlarms();

      final now = DateTime.now();
      final fiveMinBefore = breakEndTime.subtract(const Duration(minutes: 5));
      final twoMinBefore = breakEndTime.subtract(const Duration(minutes: 2));

      final NotificationDetails urgentDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'tellme_urgent_alarms',
          'Tell Me Urgent Travel Alarms',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 400, 150, 400, 150, 600]),
        ),
        iOS: const DarwinNotificationDetails(presentSound: true),
      );

      // 1. Five-minute warning alarm (id: 101)
      if (fiveMinBefore.isAfter(now)) {
        final tzFiveMin = tz.TZDateTime.from(fiveMinBefore, tz.local);
        final title5m = isArabic
            ? '⏳ بقي 5 دقائق على انطلاق الحافلة!'
            : '⏳ 5 Minutes to Departure!';
        final body5m = isArabic
            ? 'يرجى إنهاء استراحتك والعودة إلى الحافلة فوراً.'
            : 'Please wrap up and head back to the bus right away.';

        await _localNotifications.zonedSchedule(
          id: 101,
          title: title5m,
          body: body5m,
          scheduledDate: tzFiveMin,
          notificationDetails: urgentDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }

      // 2. Two-minute warning alarm (id: 103 - Workshop 04 acceptance criterion)
      if (twoMinBefore.isAfter(now)) {
        final tzTwoMin = tz.TZDateTime.from(twoMinBefore, tz.local);
        final title2m = isArabic
            ? '🚨 باقي دقيقتان فقط على التحرك!'
            : '🚨 Only 2 Minutes to Departure!';
        final body2m = isArabic
            ? 'الحافلة تستعد للانطلاق، توجه لمقعدك واضغط "صعدت الباص" فوراً.'
            : 'Bus is departing soon. Return to your seat and confirm boarding now.';

        await _localNotifications.zonedSchedule(
          id: 103,
          title: title2m,
          body: body2m,
          scheduledDate: tzTwoMin,
          notificationDetails: urgentDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }

      // 3. Zero-minute (Time's Up) alarm (id: 102)
      if (breakEndTime.isAfter(now)) {
        final tzZeroMin = tz.TZDateTime.from(breakEndTime, tz.local);
        final title0m = isArabic
            ? '🚨 انتهى وقت الاستراحة! الحافلة تغادر'
            : '🚨 Break Over! Bus is Leaving';
        final body0m = isArabic
            ? 'الحافلة تستعد للانطلاق، توجه لمقعدك واضغط "صعدت الباص".'
            : 'The bus is departing now. Return to your seat and confirm attendance.';

        await _localNotifications.zonedSchedule(
          id: 102,
          title: title0m,
          body: body0m,
          scheduledDate: tzZeroMin,
          notificationDetails: urgentDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Schedule offline alarms error: $e');
    }
  }

  Future<void> cancelAllScheduledAlarms() async {
    try {
      await _localNotifications.cancel(id: 101);
      await _localNotifications.cancel(id: 102);
      await _localNotifications.cancel(id: 103);
    } catch (e) {
      debugPrint('Cancel alarms error: $e');
    }
  }

  void dispose() {
    _inAppAlertController.close();
  }
}
