import '../../domain/entities/attachment_entity.dart';
import '../../domain/repositories/attachment_repository.dart';
import '../datasource/attachment_remote_datasource.dart';
import '../models/attachment_model.dart';

class AttachmentRepositoryImpl implements AttachmentRepository {
  final AttachmentRemoteDatasource remote;

  AttachmentRepositoryImpl(this.remote);

  @override
  Future<List<AttachmentEntity>> getAttachments(String taskId) async {
    final res = await remote.getAttachments(taskId: taskId);

    return res
        .map((e) => AttachmentModel.fromJson(e))
        .map(
          (m) => AttachmentEntity(
            uuid: m.uuid,
            filename: m.filename,
            url: m.url,
            mimeType: m.mimeType,
            size: m.size,
            createdDate: m.createdDate,
          ),
        )
        .toList();
  }
}