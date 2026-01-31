import '../../core/constants/api_constants.dart';
import '../../services/network_service.dart';

abstract class AttachmentRemoteDatasource {
  Future<List<dynamic>> getAttachments({required String taskId});
}

class AttachmentRemoteDatasourceImpl
    implements AttachmentRemoteDatasource {
  final NetworkService network;

  AttachmentRemoteDatasourceImpl(this.network);

  @override
  Future<List<dynamic>> getAttachments({
    required String taskId,
  }) async {
    final res = await network.get(
      ApiConstants.backend,
      queryParameters: {
        'c': 'Attachment',
        'm': 'index',
        'task_id': taskId,
      },
    );
    return res.data ?? [];
  }
}