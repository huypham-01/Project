import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../services/network_service.dart';

abstract class TaskRemoteDatasource {
  Future<Map<String, dynamic>> getTasks({
    required String spaceKey,
    required int page,
  });
  Future<void> updateTaskStatus({
    required String taskUuid,
    required String status,
  });
  Future<Map<String, dynamic>> createTask({
    required String title,
    required String status,
    String? parentId,
    required String spaceId,
  });
  Future<Map<String, dynamic>> getTaskDetail({required String key});
  Future<void> updateTask({
    required String uuid,
    required Map<String, dynamic> data,
  });
  Future<void> updateDetailTask({
    required String uuid,
    required Map<String, dynamic> data,
  });
  Future<void> uploadAttachment({required FormData formData});
  Future<void> deleteAttachment({required String attachmentId});
  Future<void> deleteTask({required String uuid});
  Future<void> deleteComment({required String uuid});
}

class TaskRemoteDatasourceImpl implements TaskRemoteDatasource {
  final NetworkService network;

  TaskRemoteDatasourceImpl(this.network);

  @override
  Future<Map<String, dynamic>> getTasks({
    required String spaceKey,
    required int page,
  }) async {
    final res = await network.get(
      ApiConstants.backend,
      queryParameters: {
        'c': 'Task',
        'm': 'index',
        'space_key': spaceKey,
        'page': page,
      },
    );

    return res.data;
  }

  @override
  Future<void> updateTaskStatus({
    required String taskUuid,
    required String status,
  }) async {
    final res = await network.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Task', 'm': 'update', 'uuid': taskUuid},
      data: {'status': status},
    );
    return res.data;
  }

  @override
  Future<Map<String, dynamic>> createTask({
    required String title,
    required String status,
    String? parentId,
    required String spaceId,
  }) async {
    final res = await network.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Task', 'm': 'store'},
      data: {
        'title': title,
        'status': status,
        'parent_id': parentId,
        'space_id': spaceId,
      },
    );
    return res.data;
  }

  @override
  Future<Map<String, dynamic>> getTaskDetail({required String key}) async {
    final res = await network.get(
      ApiConstants.backend,
      queryParameters: {'c': 'Work', 'm': 'show', 'uuid': key},
    );

    return res.data;
  }

  @override
  Future<void> updateTask({
    required String uuid,
    required Map<String, dynamic> data,
  }) async {
    await network.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Task', 'm': 'update', 'uuid': uuid},
      data: data,
    );
  }

  @override
  Future<void> updateDetailTask({
    required String uuid,
    required Map<String, dynamic> data,
  }) async {
    await network.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Work', 'm': 'update', 'uuid': uuid},
      data: data,
    );
  }

  @override
  Future<void> uploadAttachment({required FormData formData}) async {
    await network.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Attachment', 'm': 'store'},
      data: formData,
      isMultipart: true,
    );
  }

  @override
  Future<void> deleteAttachment({required attachmentId}) async {
    await network.post(
      ApiConstants.backend,
      queryParameters: {
        'c': 'Attachment',
        'm': 'destroy',
        'uuid': attachmentId,
      },
    );
  }

  @override
  Future<void> deleteTask({required uuid}) async {
    await network.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Task', 'm': 'destroy', 'uuid': uuid},
    );
  }

  @override
  Future<void> deleteComment({required uuid}) async {
    await network.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Comment', 'm': 'destroy', 'uuid': uuid},
    );
  }
}
