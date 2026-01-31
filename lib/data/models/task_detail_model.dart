class TaskDetailModel {
  final String uuid;
  final String title;
  final String key;
  final String status;

  final String? description;
  final int? kpiPlanned;
  final int? kpiEarned;

  final List<TaskMemberModel> assengee;
  final String? reporterName;

  final String? startDate;
  final String? dueDate;
  final int isOverdueFlag;
  final int subtasksCount;

  TaskDetailModel({
    required this.uuid,
    required this.title,
    required this.key,
    required this.status,
    this.description,
    this.kpiPlanned,
    this.kpiEarned,
    required this.assengee,
    this.reporterName,
    this.startDate,
    this.dueDate,
    required this.isOverdueFlag,
    required this.subtasksCount,
  });

  factory TaskDetailModel.fromJson(Map<String, dynamic> json) {
    return TaskDetailModel(
      uuid: json['uuid'],
      title: json['title'],
      key: json['key'],
      status: json['status'],
      description: json['description'],
      kpiPlanned: json['kpi_planned'],
      kpiEarned: json['kpi_earned'],
      assengee: (json['assignees'] as List? ?? [])
          .map((e) => TaskMemberModel.fromJson(e))
          .toList(),
      reporterName: json['reporter_username'],
      startDate: json['start_date'],
      dueDate: json['due_date'],
      isOverdueFlag: json['is_overdue_flag'],
      subtasksCount: json['subtasks_count'] ?? 0,
    );
  }
}

class TaskMemberModel {
  final String uuid;
  final String username;
  final String email;

  TaskMemberModel({
    required this.uuid,
    required this.username,
    required this.email,
  });

  factory TaskMemberModel.fromJson(Map<String, dynamic> json) {
    return TaskMemberModel(
      uuid: json['uuid'],
      username: json['username'],
      email: json['email'],
    );
  }
}
