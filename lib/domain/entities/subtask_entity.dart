class SubTaskEntity {
  final String uuid;
  final String key;
  final String title;
  final String status;
  final String? assigneeUsername;
  final bool isTem;

  SubTaskEntity({
    required this.uuid,
    required this.key,
    required this.title,
    required this.status,
    this.assigneeUsername,
    required this.isTem
  });
}