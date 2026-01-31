class SpaceDashboardModel {
  final SummaryModel summary;
  final List<StatusModel> statusChart;
  final List<ActivityModel> activities;
  final List<UrgentTaskModel> urgentTasks;

  SpaceDashboardModel({
    required this.summary,
    required this.statusChart,
    required this.activities,
    required this.urgentTasks,
  });

  factory SpaceDashboardModel.fromJson(Map<String, dynamic> json) {
    final charts = json['charts'] as Map<String, dynamic>;
    return SpaceDashboardModel(
      summary: SummaryModel.fromJson(json['summary']),
      statusChart: (charts['status'] as List)
          .map((e) => StatusModel.fromJson(e))
          .toList(),
      activities: (json['activities'] as List)
          .map((e) => ActivityModel.fromJson(e))
          .toList(),
      urgentTasks: (json['urgent_tasks'] as List)
          .map((e) => UrgentTaskModel.fromJson(e))
          .toList(),
    );
  }
}

/* ---------- sub models ---------- */

class SummaryModel {
  final int totalTasks;
  final int completedTasks;
  final int updatedTasks;
  final int createdTasks;
  final int overdue;

  SummaryModel({
    required this.totalTasks,
    required this.completedTasks,
    required this.updatedTasks,
    required this.createdTasks,
    required this.overdue,
  });

  factory SummaryModel.fromJson(Map<String, dynamic> json) {
    return SummaryModel(
      totalTasks: json['total_tasks'],
      completedTasks: json['completed_last_7'],
      updatedTasks: json['updated_last_7'],
      createdTasks: json['created_last_7'],
      overdue: json['overdue'],
    );
  }
}

class StatusModel {
  final String name;
  final int count;

  StatusModel({required this.name, required this.count});

  factory StatusModel.fromJson(Map<String, dynamic> json) {
    return StatusModel(name: json['status'], count: json['count']);
  }
}

class ActivityModel {
  final String content;
  final String createdBy;
  final String taskKey;
  final String createdDate;

  ActivityModel({
    required this.content,
    required this.createdBy,
    required this.taskKey,
    required this.createdDate,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      content: json['content'],
      createdBy: json['created_by_username'] ?? 'N/A',
      taskKey: json['task_key'],
      createdDate: json['created_date'],
    );
  }
}

class UrgentTaskModel {
  final String title;
  final String priority;
  final String assignee;

  UrgentTaskModel({
    required this.title,
    required this.priority,
    required this.assignee,
  });

  factory UrgentTaskModel.fromJson(Map<String, dynamic> json) {
    return UrgentTaskModel(
      title: json['title'],
      priority: json['priority'] ?? 'N/A',
      assignee: json['assignee_username'] ?? 'Unassigned',
    );
  }
}
