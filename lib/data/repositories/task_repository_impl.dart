import 'package:dio/dio.dart';

import '../../core/errors/network_exception.dart';
import '../../domain/entities/task_detail_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasource/spacedetails/task_remote_datasource.dart';
import '../models/task_detail_model.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDatasource remote;

  TaskRepositoryImpl(this.remote);

  @override
  Future<TaskPage> getTasks(String spaceKey, int page) async {
    final res = await remote.getTasks(spaceKey: spaceKey, page: page);

    return TaskPage(
      currentPage: res['current_page'],
      lastPage: res['last_page'],
      total: res['total'],
      tasks: (res['data'] as List)
          .map((e) => TaskModel.fromJson(e))
          .map(
            (m) => TaskEntity(
              uuid: m.uuid,
              title: m.title,
              key: m.key,
              status: parseStatus(m.status),
              priority: m.priority,
              assignees: m.assengee.map((m) {
                return UserEntity(
                  uuid: m.uuid,
                  username: m.username,
                  email: m.email,
                );
              }).toList(),
              owner: m.owner,
              reporterId: m.reporterId,
              reporter: m.reporter,
              taskType: m.taskTypeName,
              startDate: m.startDate,
              dueDate: m.dueDate,
              isOverdue: m.isOverdue == 1,
              parentTaskUuid: m.parentTaskUuid,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> updateTaskStatus({
    required String taskUuid,
    required TaskStatus status,
  }) async {
    try {
      return remote.updateTaskStatus(
        taskUuid: taskUuid,
        status: taskStatusToApi(status),
      );
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Create space failed');
    }
  }

  @override
  Future<TaskEntity> createTask({
    required String title,
    required TaskStatus status,
    String? parentId,
    required String spaceId,
  }) async {
    try {
      final res = await remote.createTask(
        title: title,
        status: 'TO DO',
        parentId: parentId,
        spaceId: spaceId,
      );

      final model = TaskModel.fromJson(res);

      return TaskEntity(
        uuid: model.uuid,
        title: model.title,
        key: model.key,
        status: parseStatus(model.status),
        priority: model.priority,
        assignees: model.assengee.map((m) {
          return UserEntity(uuid: m.uuid, username: m.username, email: m.email);
        }).toList(),
        owner: model.owner,
        reporterId: model.reporterId,
        reporter: model.reporter,
        taskType: model.taskTypeName,
        startDate: model.startDate,
        dueDate: model.dueDate,
        isOverdue: model.isOverdue == 0,
        parentTaskUuid: model.parentTaskUuid,
      );
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Create New Task failed');
    }
  }

  @override
  Future<TaskDetailEntity> getTaskDetail({required String key}) async {
    final res = await remote.getTaskDetail(key: key);

    final model = TaskDetailModel.fromJson(res);
    return TaskDetailEntity(
      uuid: model.uuid,
      title: model.title,
      key: model.key,
      status: parseStatus(model.status),
      description: model.description,
      kpiPlanned: model.kpiPlanned,
      kpiEarned: model.kpiEarned,
      assignees: model.assengee.map((m) {
        return UserEntity(uuid: m.uuid, username: m.username, email: m.email);
      }).toList(),
      reporterName: model.reporterName,
      startDate: model.startDate,
      dueDate: model.dueDate,
      isOverdue: model.isOverdueFlag == 0,
      subtasksCount: model.subtasksCount,
    );
  }

  @override
  Future<void> updateTaskTitle({
    required String uuid,
    required String title,
  }) async {
    // await remote.updateTask(uuid: uuid, data: {'title': title});
    try {
      await remote.updateTask(uuid: uuid, data: {'title': title});
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Update title failed');
    }
  }

  @override
  Future<void> updateTaskDescription({
    required String uuid,
    required String description,
  }) async {
    // await remote.updateTask(uuid: uuid, data: {'title': title});
    try {
      await remote.updateDetailTask(
        uuid: uuid,
        data: {'description': description},
      );
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Update description failed');
    }
  }

  @override
  Future<void> updateTaskAssignees({
    required String taskUuid,
    required List<String> assigneeIds,
  }) async {
    try {
      await remote.updateDetailTask(
        uuid: taskUuid,
        data: {'assignees': assigneeIds},
      );
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Update task assignee failed');
    }
  }

  @override
  Future<void> updateTaskReporter({
    required String taskUuid,
    required String reporterUuid,
  }) async {
    try {
      await remote.updateDetailTask(
        uuid: taskUuid,
        data: {'reporter': reporterUuid},
      );
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Update task reporter failed');
    }
  }

  @override
  Future<void> updateTaskStartDate({
    required String uuid,
    required String? date,
  }) async {
    // await remote.updateTask(uuid: uuid, data: {'title': title});
    try {
      await remote.updateDetailTask(uuid: uuid, data: {'start_date': date});
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Update start date failed');
    }
  }

  @override
  Future<void> updateTaskDueDate({
    required String uuid,
    required String? date,
  }) async {
    // await remote.updateTask(uuid: uuid, data: {'title': title});
    try {
      await remote.updateDetailTask(uuid: uuid, data: {'due_date': date});
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Update due date failed');
    }
  }

  @override
  Future<void> uploadAttachment({
    required String taskId,
    required String filePath,
  }) async {
    try {
      final fileName = filePath.split('/').last;

      final formData = FormData.fromMap({
        'task_id': taskId,
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });
      await remote.uploadAttachment(formData: formData);
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Upload attachment failed');
    }
  }

  @override
  Future<void> deleteAttachment({required String attachmentId}) async {
    try {
      await remote.deleteAttachment(attachmentId: attachmentId);
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Delete Attachment failed');
    }
  }

  @override
  Future<void> deleteTask({required String uuid}) async {
    try {
      await remote.deleteTask(uuid: uuid);
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Delete Task failed');
    }
  }

  @override
  Future<void> deleteComment({required String uuid}) async {
    try {
      await remote.deleteComment(uuid: uuid);
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Delete Comment failed');
    }
  }

  // String _mapStatus(TaskStatus status) {
  //   switch (status) {
  //     case TaskStatus.todo:
  //       return 'TO DO';
  //     case TaskStatus.inProgress:
  //       return 'IN PROGRESS';
  //     case TaskStatus.inReview:
  //       return 'REVIEW';
  //     case TaskStatus.done:
  //       return 'DONE';
  //   }
  // }

  TaskStatus parseStatus(String status) {
    final normalized = status.trim().toUpperCase();

    switch (normalized) {
      case 'TO DO':
        return TaskStatus.todo;
      case 'IN PROGRESS':
        return TaskStatus.inProgress;
      case 'IN REVIEW':
        return TaskStatus.inReview;
      case 'DONE':
        return TaskStatus.done;
      default:
        return TaskStatus.todo;
    }
  }

  String taskStatusToApi(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return 'TO DO';
      case TaskStatus.inProgress:
        return 'IN PROGRESS';
      case TaskStatus.inReview:
        return 'IN REVIEW';
      case TaskStatus.done:
        return 'DONE';
    }
  }
}
