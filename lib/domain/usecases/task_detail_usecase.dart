import '../entities/task_detail_entity.dart';
import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class TaskDetailUseCase {
  final TaskRepository repository;

  TaskDetailUseCase(this.repository);

  Future<TaskDetailEntity> call({required String key}) {
    return repository.getTaskDetail(key: key);
  }

  Future<void> updateTaskTitle({required String uuid, required String title}) {
    return repository.updateTaskTitle(uuid: uuid, title: title);
  }

  Future<void> updateTaskStatus({
    required String taskUuid,
    required TaskStatus status,
  }) {
    return repository.updateTaskStatus(taskUuid: taskUuid, status: status);
  }

  Future<void> updateTaskDescription({
    required String uuid,
    required String description,
  }) {
    return repository.updateTaskDescription(
      uuid: uuid,
      description: description,
    );
  }
  Future<void> updateTaskAssignees({
    required String taskUuid,
    required List<String> assigneeIds,
  }) {
    return repository.updateTaskAssignees(
      taskUuid: taskUuid,
      assigneeIds: assigneeIds,
    );
  }
  Future<void> updateReporter({
    required String taskUuid,
    required String reporterUuid,
  }) {
    return repository.updateTaskReporter(
      taskUuid: taskUuid,
      reporterUuid: reporterUuid,
    );
  }

  Future<void> updateTaskStartDate({
    required String uuid,
    required String? newStartDate,
  }) {
    return repository.updateTaskStartDate(uuid: uuid, date: newStartDate);
  }

  Future<void> updateTaskDueDate({
    required String uuid,
    required String? newDueDate,
  }) {
    return repository.updateTaskDueDate(uuid: uuid, date: newDueDate);
  }

  Future<void> uploadAttachment({
    required String taskId,
    required String filePath,
  }) {
    return repository.uploadAttachment(taskId: taskId, filePath: filePath);
  }

  Future<void> deleteAttachment({required String attachmentId}) {
    return repository.deleteAttachment(attachmentId: attachmentId);
  }
  Future<void> deleteTask({required String uuid}) {
    return repository.deleteTask(uuid: uuid);
  }
  Future<void> deleteComment({required String uuid}) {
    return repository.deleteComment(uuid: uuid);
  }

  Future<TaskEntity> createSubtask({
    required String spaceUuid,
    required String? parentTaskUuid,
    String title = 'New Task',
  }) {
    return repository.createTask(
      title: title,
      status: TaskStatus.todo,
      parentId: parentTaskUuid,
      spaceId: spaceUuid,
    );
  }
}
