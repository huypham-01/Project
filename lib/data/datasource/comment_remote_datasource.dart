import '../../core/constants/api_constants.dart';
import '../../services/network_service.dart';

abstract class CommentRemoteDatasource {
  Future<List<dynamic>> getComments({required String taskId});
  Future<void> createComment({required Map<String, dynamic> payload});
}

class CommentRemoteDatasourceImpl implements CommentRemoteDatasource {
  final NetworkService network;

  CommentRemoteDatasourceImpl(this.network);

  @override
  Future<List<dynamic>> getComments({required String taskId}) async {
    final res = await network.get(
      ApiConstants.backend,
      queryParameters: {'c': 'Comment', 'm': 'index', 'task_id': taskId},
    );
    return res.data['data'] ?? [];
  }

  @override
  Future<void> createComment({required Map<String, dynamic> payload}) async {
    final res = await network.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Comment', 'm': 'store'},
      data: {
        'content': payload['content'],
        'task_id': payload['task_id'],
        'parent_id': payload['parent_id'],
      },
    );
    return res.data;
  }
}
