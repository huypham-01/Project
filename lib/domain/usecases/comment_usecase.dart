import '../entities/comment_entity.dart';
import '../repositories/comment_repository.dart';

class CommentsUseCase {
  final CommentRepository repository;

  CommentsUseCase(this.repository);

  Future<List<CommentEntity>> call(String taskId) {
    return repository.getComments(taskId);
  }

  Future<void> createComment({required Map<String, dynamic> payload}) {
    return repository.createComment(payload: payload);
  }
}
