import 'package:firebase_messaging/firebase_messaging.dart';

class FcmService {
  static Future<String?> getToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    print('🔥 FCM TOKEN: $token');
    return token;
  }

  static void listenTokenRefresh() {
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      print('♻️ Token refreshed: $newToken');
      // TODO: gửi token mới lên backend
    });
  }
}
