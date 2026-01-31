class CommentModel {
  final String uuid;
  final String content;
  final String? username;
  final String? parentUuid;
  final DateTime createdDate;
  final List<CommentModel> children;

  CommentModel({
    required this.uuid,
    required this.content,
    required this.createdDate,
    this.parentUuid,
    this.username,
    this.children = const [],
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      uuid: json['uuid'] as String,
      content: json['content'] as String,
      username: json['user_username'],
      parentUuid: json['parent_id'],
      createdDate: DateTime.parse(json['created_date']),
      children: (json['children'] as List<dynamic>? ?? [])
          .map((e) => CommentModel.fromJson(e))
          .toList(),
    );
  }
}
