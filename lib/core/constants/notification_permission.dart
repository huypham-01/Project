import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationPermission {
  static Future<void> request() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings =
        await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print('🔔 Permission status: ${settings.authorizationStatus}');
  }
}
