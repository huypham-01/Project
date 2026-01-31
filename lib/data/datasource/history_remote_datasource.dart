import '../../core/constants/api_constants.dart';
import '../../services/network_service.dart';

abstract class HistoryRemoteDatasource {
  Future<List<dynamic>> getHistories({required String taskId});
}

class HistoryRemoteDatasourceImpl implements HistoryRemoteDatasource {
  final NetworkService network;

  HistoryRemoteDatasourceImpl(this.network);

  @override
  Future<List<dynamic>> getHistories({required String taskId}) async {
    final res = await network.get(
      ApiConstants.backend,
      queryParameters: {
        'c': 'History',
        'm': 'index',
        'task_id': taskId,
      },
    );

    return res.data['data'] ?? [];
  }
}