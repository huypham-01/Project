import 'task_detail_model.dart';

class TaskModel {
  final String uuid;
  final String title;
  final String key;
  final String status;
  final String priority;
  final List<TaskMemberModel> assengee;
  final String? owner;
  final String? reporterId;
  final String? reporter;
  final String taskTypeName;
  final String startDate;
  final String dueDate;
  final int isOverdue;
  final String? parentTaskUuid;

  TaskModel({
    required this.uuid,
    required this.title,
    required this.key,
    required this.status,
    required this.priority,
    required this.assengee,
   this.owner,
    this.reporterId,
    this.reporter,
    required this.taskTypeName,
    required this.startDate,
    required this.dueDate,
    required this.isOverdue,
    this.parentTaskUuid,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      uuid: json['uuid'],
      title: json['title'],
      key: json['key'],
      status: json['status'],
      priority: json['priority'] ?? 'N/A',
      assengee: (json['assignees'] as List? ?? [])
          .map((e) => TaskMemberModel.fromJson(e))
          .toList(),
      owner: json['owner'],
      reporterId: json['reporter'],
      reporter: json['reporter_username'],
      taskTypeName: json['task_type_name'] ?? 'Task',
      startDate: json['start_date'] ?? '',
      dueDate: json['due_date'] ?? '',
      isOverdue: json['is_overdue_flag'] ?? 0,
      parentTaskUuid: json['parent_id'],
    );
  }
}
