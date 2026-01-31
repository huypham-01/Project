import '../entities/task_all_entity.dart';

abstract class TaskAllRepository {
  Future<List<TaskAllEntity>> getAllTask({required int page, required int perPage});
}
