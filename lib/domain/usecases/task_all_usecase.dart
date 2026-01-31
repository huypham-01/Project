import '../entities/task_all_entity.dart';
import '../repositories/task_all_repository.dart';

class GetTaskAllUsecase {
  final TaskAllRepository repository;

  GetTaskAllUsecase(this.repository);

  Future<List<TaskAllEntity>> call({required int page, required int perPage}) {
    return repository.getAllTask(page: page, perPage: perPage);
  }
}
