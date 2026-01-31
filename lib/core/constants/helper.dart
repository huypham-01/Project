import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:todo/data/models/auth_token_model.dart';

import '../../domain/entities/task_entity.dart';

// final Color primaryColor = const Color.fromARGB(255, 104, 154, 235);

class AppColors {
  static final Color primaryGrey = Colors.grey[50]!;
  static const Color primaryBlue = Color(0xFF2196F3);
  static const Color accentColor = Color(0xFFFF5722);
}

class IssueData {
  static final List<Map<String, dynamic>> issueTypes = [
    {'name': 'Epic', 'icon': Icons.bolt, 'color': Colors.purple},
    {'name': 'Task', 'icon': Icons.check_box_outlined, 'color': Colors.blue},
    {'name': 'Story', 'icon': Icons.bookmark_border, 'color': Colors.green},
    {
      'name': 'Feature',
      'icon': Icons.grid_view_rounded,
      'color': Colors.green.shade700,
    },
    {
      'name': 'Request',
      'icon': Icons.add_box_outlined,
      'color': Colors.green.shade700,
    },
  ];
  static final List<Map<String, dynamic>> issuePriority = [
    {
      'name': 'Highest',
      'icon': Icons.keyboard_double_arrow_up,
      'color': Colors.redAccent,
    },
    {
      'name': 'Hight',
      'icon': Icons.keyboard_arrow_up,
      'color': Colors.redAccent,
    },
    {'name': 'Medium', 'icon': Icons.drag_handle, 'color': Colors.green},
    {
      'name': 'Low',
      'icon': Icons.keyboard_arrow_down,
      'color': Colors.blue.shade700,
    },
    {
      'name': 'Lowest',
      'icon': Icons.keyboard_double_arrow_down,
      'color': Colors.blue.shade700,
    },
  ];

  // 👇 Hàm tiện ích để lấy data theo taskType
  static Map<String, dynamic> getType(String name) {
    return issueTypes.firstWhere(
      (type) => type['name'] == name,
      orElse: () => issueTypes.first,
    );
  }

  static Map<String, dynamic> getPriority(String name) {
    return issuePriority.firstWhere(
      (type) => type['name'] == name,
      orElse: () => issuePriority.first,
    );
  }
}

extension TaskStatusStyle on TaskStatus {
  Color get bgColor {
    switch (this) {
      case TaskStatus.todo:
        return Colors.grey.shade200;
      case TaskStatus.inProgress:
        return Colors.blue.shade100;
      case TaskStatus.inReview:
        return Colors.orange.shade100;
      case TaskStatus.done:
        return Colors.green.shade100;
    }
  }

  Color get textColor {
    switch (this) {
      case TaskStatus.todo:
        return Colors.grey.shade700;
      case TaskStatus.inProgress:
        return Colors.blue.shade700;
      case TaskStatus.inReview:
        return Colors.orange.shade700;
      case TaskStatus.done:
        return Colors.green.shade700;
    }
  }

  Color get borderColor {
    return textColor.withOpacity(0.4);
  }
}

String getStatusLabel(TaskStatus status, BuildContext context) {
  switch (status) {
    case TaskStatus.todo:
      return 'Todo';
    case TaskStatus.inProgress:
      return 'In Progress';
    case TaskStatus.inReview:
      return 'In Review';
    case TaskStatus.done:
      return 'Done';
  }
}

Color getStatusColor(TaskStatus status) {
  switch (status) {
    case TaskStatus.done:
      return Colors.green;
    default:
      return Colors.grey;
  }
}

String formatDueDate(String raw) {
  if (raw.isEmpty) return '';

  try {
    // backend: "2026-01-07 13:52:11"
    final dateTime = DateTime.parse(raw.replaceFirst(' ', 'T'));
    return '${dateTime.year}/${_two(dateTime.month)}/${_two(dateTime.day)}';
  } catch (e) {
    debugPrint('Date parse error: $raw');
    return raw; // fallback
  }
}

String _two(int v) => v.toString().padLeft(2, '0');

class TokenUtils {
  static bool isExpired(String token) {
    return JwtDecoder.isExpired(token);
  }

  static AuthUserModel decodeUser(String token) {
    final decoded = JwtDecoder.decode(token);

    return AuthUserModel(
      sub: decoded['sub'] as String,
      username: decoded['username'] as String,
      roles: (decoded['role'] as List).map((r) => r['name'] as String).toList(),
    );
  }
}

bool canOpenTask({
  required TaskEntity task,
  required AuthUserModel currentUser,
}) {
  // 1. Admin thì luôn được
  if (currentUser.isAdmin) {
    return true;
  }

  final userId = currentUser.sub;

  // 2. Là owner
  if (task.owner == userId) {
    return true;
  }

  // 3. Là reporter
  if (task.reporterId != null && task.reporterId == userId) {
    return true;
  }

  // 4. Là assignee
  final isAssignee = task.assignees.any((user) => user.uuid == userId);

  if (isAssignee) {
    return true;
  }

  return false;
}
