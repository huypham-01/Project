import '../entities/attachment_entity.dart';

abstract class AttachmentRepository {
  Future<List<AttachmentEntity>> getAttachments(String taskId);
}