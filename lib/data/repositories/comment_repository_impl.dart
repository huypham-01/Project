import '../../core/errors/network_exception.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/repositories/comment_repository.dart';
import '../datasource/comment_remote_datasource.dart';
import '../models/comment_model.dart';

class CommentRepositoryImpl implements CommentRepository {
  final CommentRemoteDatasource remote;

  CommentRepositoryImpl(this.remote);

  @override
  Future<List<CommentEntity>> getComments(String taskId) async {
    final res = await remote.getComments(taskId: taskId);

    final all = res
        .map((e) => CommentModel.fromJson(e))
        .map(_mapModelToEntity)
        .toList();

    return _buildCommentTree(all);
  }

  CommentEntity _mapModelToEntity(CommentModel model) {
    return CommentEntity(
      uuid: model.uuid,
      content: model.content,
      username: model.username,
      parentUuid: model.parentUuid,
      createdDate: model.createdDate.toIso8601String(),
      children: [],
    );
  }

  List<CommentEntity> _buildCommentTree(List<CommentEntity> comments) {
    final Map<String, CommentEntity> map = {};

    // Clone & reset children
    for (final c in comments) {
      map[c.uuid] = CommentEntity(
        uuid: c.uuid,
        content: c.content,
        createdDate: c.createdDate,
        parentUuid: c.parentUuid,
        username: c.username,
        children: [],
      );
    }

    final List<CommentEntity> roots = [];

    for (final c in map.values) {
      if (c.parentUuid == null) {
        roots.add(c);
      } else {
        final parent = map[c.parentUuid];
        if (parent != null) {
          parent.children.add(c);
        }
      }
    }

    return roots;
  }
    @override
  Future<void> createComment({required Map<String, dynamic> payload}) async {
    try {
      await remote.createComment(payload: payload);
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Comment failed');
    }
  }
}
