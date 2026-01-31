class CommentEntity {
  final String uuid;
  final String content;
  final String? username;
  final String? parentUuid;
  final String createdDate;
  final List<CommentEntity> children;

  CommentEntity({
    required this.uuid,
    required this.content,
    required this.createdDate,
    this.parentUuid,
    this.username,
    this.children = const [],
  });
}
