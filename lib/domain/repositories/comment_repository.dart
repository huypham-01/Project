import '../entities/comment_entity.dart';

abstract class CommentRepository {
  Future<List<CommentEntity>> getComments(String taskId);
  Future<void> createComment({required Map<String, dynamic> payload});
}
