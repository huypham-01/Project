import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class TasksUseCase {
  final TaskRepository repository;

  TasksUseCase(this.repository);

  Future<TaskPage> call({required String spaceKey, required int page}) {
    return repository.getTasks(spaceKey, page);
  }

  Future<void> updateTaskStatus({
    required String taskUuid,
    required TaskStatus status,
  }) {
    return repository.updateTaskStatus(taskUuid: taskUuid, status: status);
  }

  Future<TaskEntity> createTask({
    required String spaceId,
    required String? parentId,
    String title = 'New Task',
  }) {
    return repository.createTask(
      title: title,
      status: TaskStatus.todo,
      parentId: parentId,
      spaceId: spaceId,
    );
  }
}
