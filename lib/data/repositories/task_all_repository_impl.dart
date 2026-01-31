import '../../domain/entities/task_all_entity.dart';
import '../../domain/repositories/task_all_repository.dart';
import '../datasource/task_all_datasource.dart';

class TaskAllRepositoryImpl implements TaskAllRepository {
  final TaskAllRemoteDatasource remote;

  TaskAllRepositoryImpl(this.remote);

  @override
  Future<List<TaskAllEntity>> getAllTask({required int page, required int perPage}) async {
    return await remote.fetchTaskAll(page: page, perPage: perPage);
  }
}