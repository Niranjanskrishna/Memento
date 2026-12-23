import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  // Create one notification plugin instance.
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Notification channel for Daily Wisdom.
  static const AndroidNotificationChannel _dailyWisdomChannel =
      AndroidNotificationChannel(
        'daily_wisdom_channel',
        'Daily Wisdom',
        description: 'Notifications containing your daily wisdom.',
        importance: Importance.high,
      );

  // Initialize notifications.
  Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create the Android notification channel.
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_dailyWisdomChannel);

    debugPrint('Notification service initialized.');
  }

  // Request permission to show notifications.
  Future<bool> requestNotificationPermission() async {
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    final granted = await androidPlugin?.requestNotificationsPermission();

    return granted ?? false;
  }

  // Show a test notification.
  Future<void> showTestNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'daily_wisdom_channel',
          'Daily Wisdom',
          channelDescription: 'Notifications containing your daily wisdom.',
          importance: Importance.high,
          priority: Priority.high,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(
      id: 1,
      title: 'Memento',
      body: 'Your notifications are working!',
      notificationDetails: notificationDetails,
      payload: 'test_notification',
    );
  }

  // Handle notification taps.
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped.');
    debugPrint('Payload: ${response.payload}');
  }
}
