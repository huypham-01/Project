import 'package:flutter/material.dart';
import '../../domain/entities/task_all_entity.dart';
import '../../domain/usecases/task_all_usecase.dart';

class TaskAllProvider extends ChangeNotifier {
  final GetTaskAllUsecase getTasksUsecase;

  TaskAllProvider(this.getTasksUsecase);

  /// Tree cha–con render UI
  List<TaskAllEntity> taskTree = [];
  List<TaskAllEntity> _allTasks = []; // Lưu tất cả tasks để filter
  final Map<String, Color> _spaceColors = {};
  final Set<Color> _usedColors = {};

  /// Filter state
  String? selectedStatus;
  DateFilterOption selectedDateFilter = DateFilterOption.all;

  /// State
  bool loading = false;
  bool loadingMore = false;
  bool hasMore = true;

  int _page = 1;
  final int _perPage = 15;

  Color getColorBySpaceKey(String spaceKey) {
    // Đã có → trả lại đúng màu
    if (_spaceColors.containsKey(spaceKey)) {
      return _spaceColors[spaceKey]!;
    }

    // Chưa có → cấp màu mới
    final color = _getNextAvailableColor();
    _spaceColors[spaceKey] = color;
    _usedColors.add(color);

    return color;
  }

  Color _getNextAvailableColor() {
    // 1️⃣ Tìm màu chưa dùng
    for (final color in _colorPalette) {
      if (!_usedColors.contains(color)) {
        return color;
      }
    }

    // 2️⃣ Nếu hết màu → fallback (quay vòng)
    return _colorPalette[_usedColors.length % _colorPalette.length];
  }

  final List<Color> _colorPalette = [
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.indigo,
    Colors.brown,
    Colors.pink,
    Colors.cyan,
    Colors.deepOrange,
  ];

  /// Lấy danh sách status từ tasks
  List<String> get availableStatuses {
    final statuses = <String>{};
    void collectStatuses(TaskAllEntity t) {
      statuses.add(t.status);
      for (final c in t.children) {
        collectStatuses(c);
      }
    }

    for (final t in _allTasks) {
      collectStatuses(t);
    }

    return statuses.toList()..sort();
  }

  /// Load lần đầu / refresh
  Future<void> loadTasks({bool refresh = false}) async {
    if (loading) return;

    if (refresh) {
      _page = 1;
      hasMore = true;
      _allTasks.clear();
      taskTree.clear();
    }

    loading = true;
    notifyListeners();

    try {
      final flatTasks = await getTasksUsecase(page: _page, perPage: _perPage);
      _appendAndBuildTree(flatTasks);
      _applyFilters();
    } catch (e) {
      debugPrint('❌ loadTasks error: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Load thêm khi scroll
  Future<void> loadMore() async {
    if (loadingMore || !hasMore) return;

    loadingMore = true;
    notifyListeners();

    try {
      _page++;
      final flatTasks = await getTasksUsecase(page: _page, perPage: _perPage);
      _appendAndBuildTree(flatTasks);
      _applyFilters();
    } catch (e) {
      debugPrint('❌ loadMore error: $e');
    } finally {
      loadingMore = false;
      notifyListeners();
    }
  }

  /// Append + rebuild tree cha–con
  void _appendAndBuildTree(List<TaskAllEntity> newTasks) {
    if (newTasks.isEmpty) {
      hasMore = false;
      return;
    }

    /// 1. Thu thập tất cả task hiện tại (flatten)
    final Map<String, TaskAllEntity> map = {};

    void collect(TaskAllEntity t) {
      map[t.uuid] = t;
      for (final c in t.children) {
        collect(c);
      }
    }

    for (final t in _allTasks) {
      collect(t);
    }

    /// 2. Add task mới
    for (final t in newTasks) {
      if (!map.containsKey(t.uuid)) {
        map[t.uuid] = t..children = [];
      }
    }

    /// 3. Rebuild tree
    final List<TaskAllEntity> roots = [];

    for (final task in map.values) {
      final parentId = task.parentId;
      if (parentId != null && map.containsKey(parentId)) {
        map[parentId]!.children.add(task);
      } else {
        roots.add(task);
      }
    }

    _allTasks = roots;
  }

  /// Thay đổi filter status
  void setStatusFilter(String? status) {
    selectedStatus = status;
    _applyFilters();
    notifyListeners();
  }

  /// Thay đổi filter ngày
  void setDateFilter(DateFilterOption option) {
    selectedDateFilter = option;
    _applyFilters();
    notifyListeners();
  }

  /// Clear tất cả filters
  void clearFilters() {
    selectedStatus = null;
    selectedDateFilter = DateFilterOption.all;
    _applyFilters();
    notifyListeners();
  }

  /// Apply filters
  void _applyFilters() {
    taskTree = _filterTasks(_allTasks);
  }

  /// Filter tasks theo status và date
  List<TaskAllEntity> _filterTasks(List<TaskAllEntity> tasks) {
    return tasks
        .where((task) {
          // Filter theo status
          if (selectedStatus != null &&
              !_matchesStatus(task, selectedStatus!)) {
            return false;
          }

          // Filter theo date
          if (!_matchesDateFilter(task)) {
            return false;
          }

          return true;
        })
        .map((task) {
          // Recursive filter children
          final filteredChildren = _filterTasks(task.children);
          return TaskAllEntity(
            uuid: task.uuid,
            title: task.title,
            key: task.key,
            startDate: task.startDate,
            dueDate: task.dueDate,
            spaceKey: task.spaceKey,
            spaceUuid: task.spaceUuid,
            status: task.status,
            parentId: task.parentId,
            reporter: task.reporter,
            children: filteredChildren,
          );
        })
        .toList();
  }

  /// Kiểm tra task hoặc children có match status không
  bool _matchesStatus(TaskAllEntity task, String status) {
    if (task.status == status) return true;
    return task.children.any((child) => _matchesStatus(child, status));
  }

  /// Kiểm tra task có match date filter không
  bool _matchesDateFilter(TaskAllEntity task) {
    if (selectedDateFilter == DateFilterOption.all) return true;
    if (task.dueDate == null) return false;

    try {
      final dueDate = DateTime.parse(task.dueDate!);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      switch (selectedDateFilter) {
        case DateFilterOption.today:
          final taskDate = DateTime(dueDate.year, dueDate.month, dueDate.day);
          return taskDate.isAtSameMomentAs(today);

        case DateFilterOption.thisWeek:
          final weekStart = today.subtract(Duration(days: today.weekday - 1));
          final weekEnd = weekStart.add(const Duration(days: 6));
          return dueDate.isAfter(weekStart) &&
              dueDate.isBefore(weekEnd.add(const Duration(days: 1)));

        case DateFilterOption.thisMonth:
          return dueDate.year == now.year && dueDate.month == now.month;

        case DateFilterOption.overdue:
          return dueDate.isBefore(now);

        case DateFilterOption.upcoming:
          return dueDate.isAfter(now);

        default:
          return true;
      }
    } catch (e) {
      debugPrint('❌ Date parse error: $e');
      return false;
    }
  }
}

/// Enum cho date filter options
enum DateFilterOption { all, today, thisWeek, thisMonth, overdue, upcoming }

extension DateFilterOptionExt on DateFilterOption {
  String get label {
    switch (this) {
      case DateFilterOption.all:
        return 'All';
      case DateFilterOption.today:
        return 'Today';
      case DateFilterOption.thisWeek:
        return 'This Week';
      case DateFilterOption.thisMonth:
        return 'This Month';
      case DateFilterOption.overdue:
        return 'Overdue';
      case DateFilterOption.upcoming:
        return 'Upcoming';
    }
  }
}
