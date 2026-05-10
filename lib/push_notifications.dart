import 'dart:async';
import 'dart:typed_data';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await NotificationService.showAlarmNotification(message);
}

@pragma('vm:entry-point')
void _onDidReceiveBackgroundNotificationResponse(
  NotificationResponse response,
) async {
  // CRITICAL: We must create a new plugin instance in the background isolate to cancel
  final FlutterLocalNotificationsPlugin backgroundPlugin =
      FlutterLocalNotificationsPlugin();

  if (response.actionId == 'ignore' ||
      response.actionId == 'Ignore' ||
      response.actionId == 'Ignore') {
    await backgroundPlugin.cancel(1001);
  }
}

class FirebaseApi {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> init() async {
    await _firebaseMessaging.requestPermission(
      announcement: true,
      providesAppNotificationSettings: true,
      alert: true,
      badge: true,
      sound: true,
      criticalAlert: true,
    );

    await NotificationService.init();

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final prefs = await SharedPreferences.getInstance();
      final bool isEnabled = prefs.getBool('enable_order_alarm') ?? true;

      if (isEnabled) {
        await NotificationService.showAlarmNotification(message);
      }
    });
  }
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String channelId = 'high_importance_alarm_channel_v6';
  static const String channelName = 'Incoming Order Alarms';
  static const String channelDesc = 'Persistent alarm for new orders';

  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Foreground/App Open interactions
        if (response.actionId == 'ignore') {
          await cancel(1001);
        } else if (response.actionId == 'accept') {
          // Add navigation logic here if needed
          await cancel(1001);
        }
      },
      onDidReceiveBackgroundNotificationResponse:
          _onDidReceiveBackgroundNotificationResponse,
    );

    final AndroidNotificationChannel channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDesc,
      importance: Importance.max,
      vibrationPattern: Int64List.fromList(const [0, 1000, 1000, 1000]),
      showBadge: true,
      sound: const RawResourceAndroidNotificationSound('vendor_notifi'),
      enableVibration: true,
      playSound: true,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  static Future<void> showAlarmNotification(RemoteMessage message) async {
    // 1. Read from DATA block (This is where your title/body should be now)
    final String title = message.data['title'] ?? "New Order";
    final String body = message.data['body'] ?? "Tap to view details";

    const int notificationId = 1001;

    await _notificationsPlugin.show(
      notificationId,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDesc,
          importance: Importance.max,
          priority: Priority.max,

          // 4 = FLAG_INSISTENT (Loops sound until cancelled/interacted)
          additionalFlags: Int32List.fromList(<int>[4]),

          ongoing: true, // Prevents swipe to dismiss
          autoCancel: false, // Prevents body tap from dismissing
          fullScreenIntent: true, // Wakes screen
          timeoutAfter: 10000,

          category: AndroidNotificationCategory.alarm,
          visibility: NotificationVisibility.public,

          sound: const RawResourceAndroidNotificationSound('vendor_notifi'),
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 1000, 1000, 1000]),

          color: const Color.fromARGB(255, 0, 200, 83),

          actions: <AndroidNotificationAction>[
            const AndroidNotificationAction(
              'ignore',
              'IGNORE',
              titleColor: Color.fromARGB(255, 255, 17, 0),
              showsUserInterface: false,

              semanticAction: SemanticAction.delete,
              cancelNotification: false,
            ),
            const AndroidNotificationAction(
              'accept',
              'ACCEPT',
              titleColor: Color.fromARGB(255, 0, 200, 83),
              showsUserInterface: true,
              cancelNotification: false,
            ),
          ],
        ),
      ),
      payload: message.data['order_id'] ?? 'default',
    );
  }

  static Future<void> cancel(int id) async {
    await _notificationsPlugin.cancel(id);
  }
}
