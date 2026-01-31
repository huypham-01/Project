class NotificationEntity {
  final String uuid;
  final String spaceId;
  final String taskId;
  final String? parentId;
  final String content;
  final DateTime receivedAt;

  NotificationEntity({
    required this.uuid,
    required this.spaceId,
    required this.taskId,
    this.parentId,
    required this.content,
    required this.receivedAt,
  });
}