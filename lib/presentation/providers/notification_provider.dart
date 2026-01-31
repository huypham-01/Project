import 'package:flutter/material.dart';

import '../../domain/entities/notification_entity.dart';
import '../../domain/usecases/get_my_notifications_usecase.dart';

class NotificationProvider extends ChangeNotifier {
  final GetMyNotificationsUseCase getMyNotificationsUseCase;

  NotificationProvider(this.getMyNotificationsUseCase);

  List<NotificationEntity> notifications = [];
  bool isLoading = false;

  Future<void> loadNotifications() async {
    isLoading = true;
    notifyListeners();

    try {
      notifications = await getMyNotificationsUseCase();
    } catch (e) {
      debugPrint('Load notifications error: $e');
    }

    isLoading = false;
    notifyListeners();
  }
}