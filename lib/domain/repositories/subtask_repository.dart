import '../entities/subtask_entity.dart';

abstract class SubtaskRepository {
  Future<List<SubTaskEntity>> getSubTasks(String taskId);
}