import 'package:intl/intl.dart';

import 'user_entity.dart';

enum TaskStatus { todo, inProgress, inReview, done }

class TaskEntity {
  final String uuid;
  final String title;
  final String key;
  TaskStatus status;
  final String priority;
  final List<UserEntity> assignees;
  final String? owner;
  final String? reporterId;
  final String? reporter;
  final String taskType;
  final String startDate;
  final String dueDate;
  final bool isOverdue;
  final String? parentTaskUuid;
  TaskEntity({
    required this.uuid,
    required this.title,
    required this.key,
    required this.status,
    required this.priority,
    required this.assignees,
    this.owner,
    this.reporterId,
    this.reporter,
    required this.taskType,
    required this.startDate,
    required this.dueDate,
    required this.isOverdue,
    this.parentTaskUuid,
  });

  /// ================= FORMAT DATE =================

  /// DateTime của dueDate
  DateTime? get dueDateTime {
    if (dueDate.isEmpty) return null;
    try {
      return DateTime.parse(dueDate);
    } catch (_) {
      return null;
    }
  }

  /// Chỉ lấy yyyy-MM-dd (UI dùng cái này)
  String get dueDateOnly {
    final date = dueDateTime;
    if (date == null) return '';
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// (Optional) start date nếu cần
  DateTime? get startDateTime {
    if (startDate.isEmpty) return null;
    try {
      return DateTime.parse(startDate);
    } catch (_) {
      return null;
    }
  }

  String get startDateOnly {
    final date = startDateTime;
    if (date == null) return '';
    return DateFormat('yyyy-MM-dd').format(date);
  }
}

class TaskPage {
  final int currentPage;
  final int lastPage;
  final int total;
  final List<TaskEntity> tasks;

  TaskPage({
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.tasks,
  });
}
