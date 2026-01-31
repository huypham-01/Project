
import '../entities/attachment_entity.dart';
import '../repositories/attachment_repository.dart';

class GetAttachmentsUseCase {
  final AttachmentRepository repository;

  GetAttachmentsUseCase(this.repository);

  Future<List<AttachmentEntity>> call(String taskId) {
    return repository.getAttachments(taskId);
  }
}