import 'package:todo/core/constants/api_constants.dart';
import 'package:todo/services/network_service.dart';

import '../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<List<NotificationModel>> getMyNotifications();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final NetworkService networkService;

  NotificationRemoteDataSourceImpl(this.networkService);

  @override
  Future<List<NotificationModel>> getMyNotifications() async {
    final response = await networkService.get(
      ApiConstants.backend,
      queryParameters: {'c': 'Notification', 'm': 'getMyNotifications'}
        ..removeWhere((k, v) => v == null),
    );

    final List data = response.data['data'];
    return data.map((e) => NotificationModel.fromJson(e)).toList();
  }
}
