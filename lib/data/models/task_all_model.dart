import '../../domain/entities/task_all_entity.dart';

class TaskAllModel extends TaskAllEntity {
  TaskAllModel({
    required super.uuid,
    required super.title,
    required super.status,
    required super.key,
    super.startDate,
    super.dueDate,
    required super.spaceKey,
    required super.spaceUuid,
    super.parentId,
    super.reporter,
  });

  factory TaskAllModel.fromJson(Map<String, dynamic> json) {
    return TaskAllModel(
      uuid: json['uuid'],
      title: json['title'],
      status: json['status'],
      key: json['key'],
      startDate: json['start_date'],
      dueDate: json['due_date'],
      spaceKey: json['space_key'],
      spaceUuid: json['space_id'],
      reporter: json['reporter_username'],
      parentId: json['parent_id'],
    );
  }
}
