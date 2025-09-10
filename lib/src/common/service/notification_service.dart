// notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../model/app_notification_model.dart';
import 'api/user_service.dart';
import 'api/api_client.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(initSettings);

    // Foreground listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showNotification(message);
    });
  }

  Future<void> showNotification(RemoteMessage message) async {
    final data = message.data;
    final title = data['title'] ?? 'No title';
    final body = data['body'] ?? 'No body';
    final dateFormatter =
        DateFormat("dd.MM.yyyy HH:mm"); // yoki xohlaganing format
    final nowString = dateFormatter.format(DateTime.now());

    // 1️⃣ Hive ga saqlash
    final box = await Hive.openBox<AppNotification>('notificationsBox');
    final notification = AppNotification(
      title: title,
      message: body,
      time: nowString,
      isRead: false,
    );
    await box.add(notification);

    // 2️⃣ Flutter Local Notification ko'rsatish
    final androidDetails = AndroidNotificationDetails(
      'fcm_channel',
      'Push Notifications',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
        htmlFormatBigText: true,
        htmlFormatContentTitle: true,
      ),
    );

    const iosDetails = DarwinNotificationDetails();

    final platformDetails =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000, // unique id
      title,
      body,
      platformDetails,
    );
  }
}

Future<void> requestNotificationPermission() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    print("📲 Notification ruxsat berildi");
  } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    print("📲 Provisional ruxsat");
  } else {
    print("📲 Ruxsat berilmadi");
  }
}

Future<void> setupFcmToken(int userId) async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  final apiService = UserService(ApiClient().dio);

  // Token olish
  String? token = await messaging.getToken();
  print("✅ FCM Token: $token");

  if (token != null) {
    await apiService.saveTokenToBackend(userId: userId, token: token);
  }

  // Token yangilanganda ham yuborish
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
    print("🔄 Token yangilandi: $newToken");
    apiService.saveTokenToBackend(userId: userId, token: newToken);
  });
}
