import 'package:flutter/material.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/tasks_usecase.dart';

class TaskProvider extends ChangeNotifier {
  final TasksUseCase tasksUseCase;

  TaskProvider(this.tasksUseCase);

  final List<TaskEntity> _tasks = [];
  List<TaskEntity> get tasks => _tasks;

  int _total = 0;
  int get total => _total;

  int _page = 1;
  bool loading = false;
  bool hasMore = true;

  Future<void> load(String spaceKey, {bool loadMore = false}) async {
    if (loading) return;

    loading = true;

    if (!loadMore) {
      _page = 1;
      _tasks.clear();
      hasMore = true;
    }

    try {
      final TaskPage pageData = await tasksUseCase(
        spaceKey: spaceKey,
        page: _page,
      );

      _tasks.addAll(pageData.tasks);
      _total = pageData.total;

      _page++;
      hasMore = _page <= pageData.lastPage;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> updateStatus({
    required TaskEntity task,
    required TaskStatus newStatus,
  }) async {
    final oldStatus = task.status;

    // ✅ Optimistic update
    task.status = newStatus;
    notifyListeners();

    try {
      await tasksUseCase.updateTaskStatus(
        taskUuid: task.uuid,
        status: newStatus,
      );
    } catch (e) {
      // ❌ rollback nếu lỗi
      task.status = oldStatus;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> createTodoTask(String spaceId, String? parentId) async {
    try {
      final newTask = await tasksUseCase.createTask(spaceId: spaceId, parentId: parentId );
      _tasks.insert(0, newTask);
      _total++;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}
