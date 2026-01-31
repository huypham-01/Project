import '../entities/task_detail_entity.dart';
import '../entities/task_entity.dart';

abstract class TaskRepository {
  Future<TaskPage> getTasks(String spaceKey, int page);
  Future<void> updateTaskStatus({
    required String taskUuid,
    required TaskStatus status,
  });
  Future<TaskEntity> createTask({
    required String title,
    required TaskStatus status,
    required String? parentId,
    required String spaceId,
  });
  Future<TaskDetailEntity> getTaskDetail({required String key});

  Future<void> updateTaskTitle({required String uuid, required String title});
  Future<void> updateTaskDescription({
    required String uuid,
    required String description,
  });
  Future<void> updateTaskAssignees({
    required String taskUuid,
    required List<String> assigneeIds,
  });
  Future<void> updateTaskReporter({
    required String taskUuid,
    required String reporterUuid,
  });
  Future<void> updateTaskStartDate({
    required String uuid,
    required String? date,
  });
  Future<void> updateTaskDueDate({
    required String uuid,
    required String? date,
  });
  Future<void> uploadAttachment({
    required String taskId,
    required String filePath,
  });
  Future<void> deleteAttachment({
    required String attachmentId,
  });
  Future<void> deleteTask({
    required String uuid,
  });
  Future<void> deleteComment({
    required String uuid,
  });
}
