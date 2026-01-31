import '../entities/subtask_entity.dart';
import '../repositories/subtask_repository.dart';

class GetSubTasksUseCase {
  final SubtaskRepository repo;

  GetSubTasksUseCase(this.repo);

  Future<List<SubTaskEntity>> call(String parentId) {
    return repo.getSubTasks(parentId);
  }
}