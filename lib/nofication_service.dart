import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(initializationSettings);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> showTransactionNotification({
    required String type,
    required double amount,
    required double remaining,
  }) async {
    String title = '';
    String body = '';

    if (type == 'budget') {
      title = 'Budget Added 💰';
      body = 'You added ${amount.toStringAsFixed(2)} EGP. Remaining: ${remaining.toStringAsFixed(2)} EGP';
    } else {
      title = 'Expense Recorded 📉';
      body = 'You spent ${amount.toStringAsFixed(2)} EGP. Remaining: ${remaining.toStringAsFixed(2)} EGP';
    }

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'budget_channel_id',
      'Budget Notifications',
      importance: Importance.max,
      priority: Priority.high,
      onlyAlertOnce: true,
    );

    const NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      1,
      title,
      body,
      platformDetails,
    );
  }
}