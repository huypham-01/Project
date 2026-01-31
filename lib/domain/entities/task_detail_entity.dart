import 'task_entity.dart';
import 'user_entity.dart';

class TaskDetailEntity {
  final String uuid;
  final String title;
  final String key;
  final TaskStatus status;

  final String? description;
  final int? kpiPlanned;
  final int? kpiEarned;
  final List<UserEntity> assignees;
  final String? reporterName;

  final String? startDate;
  final String? dueDate;
  final bool isOverdue;

  final int subtasksCount;

  TaskDetailEntity({
    required this.uuid,
    required this.title,
    required this.key,
    required this.status,
    this.description,
    this.kpiPlanned,
    this.kpiEarned,
    required this.assignees,
    this.reporterName,
    this.startDate,
    this.dueDate,
    required this.isOverdue,
    required this.subtasksCount,
  });
}
