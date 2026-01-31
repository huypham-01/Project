import '../../domain/entities/notification_entity.dart';

class NotificationModel extends NotificationEntity {
  NotificationModel({
    required super.uuid,
    required super.spaceId,
    required super.taskId,
    super.parentId,
    required super.content,
    required super.receivedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      uuid: json['uuid'],
      spaceId: json['space_id'],
      taskId: json['task_id'],
      parentId: json['parent_id'],
      content: json['content'],
      receivedAt: DateTime.parse(json['received_at']),
    );
  }
}
