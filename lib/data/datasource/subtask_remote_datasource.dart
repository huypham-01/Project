import '../../core/constants/api_constants.dart';
import '../../services/network_service.dart';

abstract class SubtaskRemoteDatasource {
  Future<List<dynamic>> getSubTasks({required String taskId});
}

class SubtaskRemoteDatasourceImpl
    implements SubtaskRemoteDatasource {
  final NetworkService network;

  SubtaskRemoteDatasourceImpl(this.network);

  @override
  Future<List<dynamic>> getSubTasks({
    required String taskId,
  }) async {
    final res = await network.get(
      ApiConstants.backend,
      queryParameters: {
        'c': 'Work',
        'm': 'index',
        'parent_id': taskId,
      },
    );
    return res.data['data'] ?? [];
  }
}