class SpaceDashboard {
  final int totalTasks;
  final int completedTasks;
  final int updatedTasks;
  final int createdTasks;
  final int overdue;
  final List<Status> chart;
  final List<Activity> activities;
  final List<UrgentTask> urgentTasks;

  SpaceDashboard({
    required this.totalTasks,
    required this.completedTasks,
    required this.updatedTasks,
    required this.createdTasks,
    required this.overdue,
    required this.chart,
    required this.activities,
    required this.urgentTasks,
  });
}
class Status {
  final String name;
  final int count;

  Status({
    required this.name,
    required this.count,
  });
}
class Activity {
  final String content;
  final String createdBy;
  final String taskKey;
  final String createdDate;

  Activity({
    required this.content,
    required this.createdBy,
    required this.taskKey,
    required this.createdDate,
  });
}

class UrgentTask {
  final String title;
  final String priority;
  final String assignee;

  UrgentTask({
    required this.title,
    required this.priority,
    required this.assignee,
  });
}
