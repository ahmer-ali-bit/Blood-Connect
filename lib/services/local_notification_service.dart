import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ═════════════════════════════════════════════
  // 🚀 INITIALIZE
  // Call this in main.dart
  // ═════════════════════════════════════════════
  static Future<void> initialize() async {
    // Android
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS
    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Initialization settings
    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    // Initialize plugin
    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        debugPrint('🔔 Notification tapped: ${details.payload}');
      },
    );

    // ═════════════════════════════════════════════
    // 🔔 ANDROID NOTIFICATION CHANNEL
    // ═════════════════════════════════════════════
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'blood_connect_channel',
      'Blood Connect Notifications',
      description: 'Notifications for new blood requests and updates',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    // ═════════════════════════════════════════════
    // 🔐 ANDROID 13+ NOTIFICATION PERMISSION
    // ═════════════════════════════════════════════
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // ═════════════════════════════════════════════
  // 🔔 SHOW POPUP NOTIFICATION
  // ═════════════════════════════════════════════
  static Future<void> showNotification({
    required String title,
    required String body,
    String type = 'info',
  }) async {
    // Notification colour
    Color notificationColor = const Color(0xFFD3101B);

    if (type == 'urgent') {
      notificationColor = const Color(0xFFD3101B);
    }

    // ═════════════════════════════════════════════
    // Android notification details
    // ═════════════════════════════════════════════
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'blood_connect_channel',
          'Blood Connect Notifications',
          channelDescription: 'Real-time blood request updates',
          importance: Importance.max,
          priority: Priority.high,
          color: notificationColor,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(body),
        );

    // ═════════════════════════════════════════════
    // iOS notification details
    // ═════════════════════════════════════════════
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    // ═════════════════════════════════════════════
    // Notification details
    // ═════════════════════════════════════════════
    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // ═════════════════════════════════════════════
    // SHOW NOTIFICATION
    // ═════════════════════════════════════════════
    await _plugin.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: details,
      payload: type,
    );
  }
}
