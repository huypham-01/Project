import '../../core/constants/api_constants.dart';
import '../../services/network_service.dart';
import '../models/task_all_model.dart';

abstract class TaskAllRemoteDatasource {
  Future<List<TaskAllModel>> fetchTaskAll({
    required int page,
    required int perPage,
  });
}

class TaskAllRemoteDatasourceImpl implements TaskAllRemoteDatasource {
  final NetworkService networkService;

  TaskAllRemoteDatasourceImpl(this.networkService);

  @override
  Future<List<TaskAllModel>> fetchTaskAll({
    required int page,
    required int perPage,
  }) async {
    final response = await networkService.get(
      ApiConstants.backend,
      queryParameters: {
        'c': 'Task',
        'm': 'index',
        'per_page': perPage,
        'page': page,
        'my_tasks': true,
      }..removeWhere((k, v) => v == null),
    );

    final List data = response.data['data'];
    return data.map((e) => TaskAllModel.fromJson(e)).toList();
  }
}
