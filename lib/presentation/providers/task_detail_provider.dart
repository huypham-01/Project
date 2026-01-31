import 'package:flutter/material.dart';
import 'package:todo/domain/usecases/get_histories_usecase.dart';
import '../../domain/entities/attachment_entity.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/entities/history_entity.dart';
import '../../domain/entities/subtask_entity.dart';
import '../../domain/entities/task_detail_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/get_attachments_usecase.dart';
import '../../domain/usecases/comment_usecase.dart';
import '../../domain/usecases/get_subtasks_usecase.dart';
import '../../domain/usecases/task_detail_usecase.dart';
import '../../domain/usecases/user_usecase.dart';

class TaskDetailProvider extends ChangeNotifier {
  final TaskDetailUseCase taskDetailUseCase;
  final GetAttachmentsUseCase getAttachments;
  final GetSubTasksUseCase getSubTasks;
  final CommentsUseCase comments;
  final GetHistoriesUseCase getHistories;
  final UsersUseCase users;

  TaskDetailProvider(
    this.taskDetailUseCase,
    this.getAttachments,
    this.getSubTasks,
    this.comments,
    this.getHistories,
    this.users,
  );

  TaskDetailEntity? _task;
  List<AttachmentEntity> attachments = [];
  List<SubTaskEntity> subtasks = [];
  List<CommentEntity> comment = [];
  List<HistoryEntity> histories = [];
  List<UserEntity> spaceUsers = [];
  TaskDetailEntity? get task => _task;

  bool loading = false;
  bool updatingTitle = false;
  bool updatingDescription = false;
  bool updatingAssignee = false;
  bool updatingReporter = false;
  bool updatingStartDate = false;
  bool updatingDueDate = false;
  bool clearStart = false;
  bool clearDue = false;
  bool uploadAtt = false;
  bool createSub = false;
  bool addCom = false;
  bool loadingUsers = false;
  String? error;

  void reset() {
    _task = null;
    error = null;
    loading = false;
    notifyListeners();
  }

  Future<void> load(String uuid) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      _task = await taskDetailUseCase(key: uuid);
      if (task != null) {
        attachments = await getAttachments(task!.uuid);
        subtasks = await getSubTasks(task!.uuid);
        comment = await comments(task!.uuid);
        histories = await getHistories(taskId: task!.uuid);
      }
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> updateTitle(String newTitle) async {
    if (_task == null) return;

    updatingTitle = true;
    error = null;
    notifyListeners();

    try {
      await taskDetailUseCase.updateTaskTitle(
        uuid: _task!.uuid,
        title: newTitle,
      );

      // cập nhật local task
      _task = TaskDetailEntity(
        uuid: _task!.uuid,
        title: newTitle.trim(),
        key: _task!.key,
        status: _task!.status,
        description: _task!.description,
        kpiPlanned: _task!.kpiPlanned,
        kpiEarned: _task!.kpiEarned,
        assignees: _task!.assignees,
        startDate: _task!.startDate,
        dueDate: _task!.dueDate,
        isOverdue: _task!.isOverdue,
        subtasksCount: _task!.subtasksCount,
      );

      // reload histories (rất quan trọng)
      histories = await getHistories(taskId: _task!.uuid);
    } catch (e) {
      error = e.toString();
    } finally {
      updatingTitle = false;
      notifyListeners();
    }
  }

  Future<void> updateStatus(TaskStatus newStatus) async {
    if (_task == null) return;

    final oldStatus = _task!.status;

    // Optimistic UI
    _task = TaskDetailEntity(
      uuid: _task!.uuid,
      title: _task!.title,
      key: _task!.key,
      status: newStatus,
      description: _task!.description,
      kpiPlanned: _task!.kpiPlanned,
      kpiEarned: _task!.kpiEarned,
      assignees: _task!.assignees,
      startDate: _task!.startDate,
      dueDate: _task!.dueDate,
      isOverdue: _task!.isOverdue,
      subtasksCount: _task!.subtasksCount,
    );
    notifyListeners();

    try {
      await taskDetailUseCase.updateTaskStatus(
        taskUuid: _task!.uuid,
        status: newStatus,
      );

      // reload history (backend thường auto ghi log)
      histories = await getHistories(taskId: _task!.uuid);
      notifyListeners();
    } catch (e) {
      // rollback nếu lỗi
      _task = TaskDetailEntity(
        uuid: _task!.uuid,
        title: _task!.title,
        key: _task!.key,
        status: oldStatus,
        description: _task!.description,
        kpiPlanned: _task!.kpiPlanned,
        kpiEarned: _task!.kpiEarned,
        assignees: _task!.assignees,
        startDate: _task!.startDate,
        dueDate: _task!.dueDate,
        isOverdue: _task!.isOverdue,
        subtasksCount: _task!.subtasksCount,
      );
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateDescription(String newDescription) async {
    if (_task == null) return;

    updatingDescription = true;
    error = null;
    notifyListeners();

    try {
      await taskDetailUseCase.updateTaskDescription(
        uuid: _task!.uuid,
        description: newDescription.trim(),
      );

      // cập nhật local task
      _task = TaskDetailEntity(
        uuid: _task!.uuid,
        title: _task!.title,
        key: _task!.key,
        status: _task!.status,
        description: newDescription.trim(),
        kpiPlanned: _task!.kpiPlanned,
        kpiEarned: _task!.kpiEarned,
        assignees: _task!.assignees,
        startDate: _task!.startDate,
        dueDate: _task!.dueDate,
        isOverdue: _task!.isOverdue,
        subtasksCount: _task!.subtasksCount,
      );

      // reload histories (backend thường auto log)
      histories = await getHistories(taskId: _task!.uuid);
    } catch (e) {
      error = e.toString();
    } finally {
      updatingDescription = false;
      notifyListeners();
    }
  }

  Future<void> updateAssigneesBulk(List<String> userIds) async {
    if (_task == null) return;

    final oldAssignees = _task!.assignees;

    // optimistic update
    final selectedUsers = spaceUsers
        .where((u) => userIds.contains(u.uuid))
        .toList();

    _task = TaskDetailEntity(
      uuid: _task!.uuid,
      title: _task!.title,
      key: _task!.key,
      status: _task!.status,
      description: _task!.description,
      kpiPlanned: _task!.kpiPlanned,
      kpiEarned: _task!.kpiEarned,
      assignees: selectedUsers,
      startDate: _task!.startDate,
      dueDate: _task!.dueDate,
      isOverdue: _task!.isOverdue,
      subtasksCount: _task!.subtasksCount,
    );
    updatingAssignee = true;
    notifyListeners();

    try {
      await taskDetailUseCase.updateTaskAssignees(
        taskUuid: _task!.uuid,
        assigneeIds: userIds,
      );

      histories = await getHistories(taskId: _task!.uuid);
    } catch (e) {
      // rollback
      _task = TaskDetailEntity(
        uuid: _task!.uuid,
        title: _task!.title,
        key: _task!.key,
        status: _task!.status,
        description: _task!.description,
        kpiPlanned: _task!.kpiPlanned,
        kpiEarned: _task!.kpiEarned,
        assignees: oldAssignees,
        startDate: _task!.startDate,
        dueDate: _task!.dueDate,
        isOverdue: _task!.isOverdue,
        subtasksCount: _task!.subtasksCount,
      );
      rethrow;
    } finally {
      updatingAssignee = false;
      notifyListeners();
    }
  }

  Future<void> updateReporter({
    required String reporterUuid,
    required String reporterName,
  }) async {
    if (_task == null) return;

    final oldReporterName = _task!.reporterName;

    // optimistic update
    _task = TaskDetailEntity(
      uuid: _task!.uuid,
      title: _task!.title,
      key: _task!.key,
      status: _task!.status,
      description: _task!.description,
      kpiPlanned: _task!.kpiPlanned,
      kpiEarned: _task!.kpiEarned,
      assignees: _task!.assignees,
      reporterName: reporterName,
      startDate: _task!.startDate,
      dueDate: _task!.dueDate,
      isOverdue: _task!.isOverdue,
      subtasksCount: _task!.subtasksCount,
    );

    updatingReporter = true;
    notifyListeners();

    try {
      await taskDetailUseCase.updateReporter(
        taskUuid: _task!.uuid,
        reporterUuid: reporterUuid,
      );

      histories = await getHistories(taskId: _task!.uuid);
    } catch (e) {
      // rollback nếu lỗi
      _task = TaskDetailEntity(
        uuid: _task!.uuid,
        title: _task!.title,
        key: _task!.key,
        status: _task!.status,
        description: _task!.description,
        kpiPlanned: _task!.kpiPlanned,
        kpiEarned: _task!.kpiEarned,
        assignees: _task!.assignees,
        reporterName: oldReporterName,
        startDate: _task!.startDate,
        dueDate: _task!.dueDate,
        isOverdue: _task!.isOverdue,
        subtasksCount: _task!.subtasksCount,
      );
      rethrow;
    } finally {
      updatingReporter = false;
      notifyListeners();
    }
  }

  Future<void> updateStartDate(String newStartDate) async {
    if (_task == null) return;

    final oldStartDate = _task!.startDate;

    // optimistic update
    _task = TaskDetailEntity(
      uuid: _task!.uuid,
      title: _task!.title,
      key: _task!.key,
      status: _task!.status,
      description: _task!.description,
      kpiPlanned: _task!.kpiPlanned,
      kpiEarned: _task!.kpiEarned,
      assignees: _task!.assignees,
      startDate: newStartDate,
      dueDate: _task!.dueDate,
      isOverdue: _task!.isOverdue,
      subtasksCount: _task!.subtasksCount,
    );

    updatingStartDate = true;
    notifyListeners();

    try {
      await taskDetailUseCase.updateTaskStartDate(
        uuid: _task!.uuid,
        newStartDate: newStartDate,
      );

      histories = await getHistories(taskId: _task!.uuid);
    } catch (e) {
      // rollback
      _task = TaskDetailEntity(
        uuid: _task!.uuid,
        title: _task!.title,
        key: _task!.key,
        status: _task!.status,
        description: _task!.description,
        kpiPlanned: _task!.kpiPlanned,
        kpiEarned: _task!.kpiEarned,
        assignees: _task!.assignees,
        startDate: oldStartDate,
        dueDate: _task!.dueDate,
        isOverdue: _task!.isOverdue,
        subtasksCount: _task!.subtasksCount,
      );
      rethrow;
    } finally {
      updatingStartDate = false;
      notifyListeners();
    }
  }

  Future<void> updateDueDate(String newDueDate) async {
    if (_task == null) return;

    final oldDueDate = _task!.dueDate;

    // optimistic update
    _task = TaskDetailEntity(
      uuid: _task!.uuid,
      title: _task!.title,
      key: _task!.key,
      status: _task!.status,
      description: _task!.description,
      kpiPlanned: _task!.kpiPlanned,
      kpiEarned: _task!.kpiEarned,
      assignees: _task!.assignees,
      startDate: _task!.startDate,
      dueDate: newDueDate,
      isOverdue: _task!.isOverdue,
      subtasksCount: _task!.subtasksCount,
    );

    updatingDueDate = true;
    notifyListeners();

    try {
      await taskDetailUseCase.updateTaskDueDate(
        uuid: _task!.uuid,
        newDueDate: newDueDate,
      );

      histories = await getHistories(taskId: _task!.uuid);
    } catch (e) {
      // rollback
      _task = TaskDetailEntity(
        uuid: _task!.uuid,
        title: _task!.title,
        key: _task!.key,
        status: _task!.status,
        description: _task!.description,
        kpiPlanned: _task!.kpiPlanned,
        kpiEarned: _task!.kpiEarned,
        assignees: _task!.assignees,
        startDate: _task!.startDate,
        dueDate: oldDueDate,
        isOverdue: _task!.isOverdue,
        subtasksCount: _task!.subtasksCount,
      );
      rethrow;
    } finally {
      updatingDueDate = false;
      notifyListeners();
    }
  }

  Future<void> clearStartDate() async {
    if (_task == null) return;

    clearStart = true;
    notifyListeners();

    try {
      await taskDetailUseCase.updateTaskStartDate(
        uuid: _task!.uuid,
        newStartDate: null,
      );

      _task = TaskDetailEntity(
        uuid: _task!.uuid,
        title: _task!.title,
        key: _task!.key,
        status: _task!.status,
        description: _task!.description,
        kpiPlanned: _task!.kpiPlanned,
        kpiEarned: _task!.kpiEarned,
        assignees: _task!.assignees,
        startDate: null,
        dueDate: _task!.dueDate,
        isOverdue: _task!.isOverdue,
        subtasksCount: _task!.subtasksCount,
      );

      histories = await getHistories(taskId: _task!.uuid);
    } finally {
      clearStart = false;
      notifyListeners();
    }
  }

  Future<void> clearDueDate() async {
    if (_task == null) return;

    clearDue = true;
    notifyListeners();

    try {
      await taskDetailUseCase.updateTaskDueDate(
        uuid: _task!.uuid,
        newDueDate: null,
      );

      _task = TaskDetailEntity(
        uuid: _task!.uuid,
        title: _task!.title,
        key: _task!.key,
        status: _task!.status,
        description: _task!.description,
        kpiPlanned: _task!.kpiPlanned,
        kpiEarned: _task!.kpiEarned,
        assignees: _task!.assignees,
        startDate: _task!.startDate,
        dueDate: null,
        isOverdue: _task!.isOverdue,
        subtasksCount: _task!.subtasksCount,
      );

      histories = await getHistories(taskId: _task!.uuid);
    } finally {
      clearDue = false;
      notifyListeners();
    }
  }

  Future<void> uploadAttachment(String filePath) async {
    if (_task == null) return;

    uploadAtt = true;
    notifyListeners();

    try {
      await taskDetailUseCase.uploadAttachment(
        taskId: _task!.uuid,
        filePath: filePath,
      );

      // reload list
      attachments = await getAttachments(_task!.uuid);
    } catch (e) {
      error = e.toString();
    } finally {
      uploadAtt = false;
      notifyListeners();
    }
  }

  Future<void> deleteAttachment(String attachmentId) async {
    try {
      await taskDetailUseCase.deleteAttachment(attachmentId: attachmentId);

      attachments.removeWhere((e) => e.uuid == attachmentId);

      if (hasListeners) notifyListeners();
    } catch (e) {
      error = e.toString();
      if (hasListeners) notifyListeners();
    }
  }

  Future<void> createSubtask(String spaceUuid, String parentTaskUuid) async {
    try {
      createSub = true;

      // Subtask giả
      subtasks = [
        SubTaskEntity(
          uuid: 'temp',
          title: 'Creating...',
          key: '.....',
          status: '.....',
          isTem: true,
        ),
        ...subtasks,
      ];
      notifyListeners();

      await taskDetailUseCase.createSubtask(
        spaceUuid: spaceUuid,
        parentTaskUuid: parentTaskUuid,
      );

      subtasks = await getSubTasks(parentTaskUuid);
    } catch (e) {
      error = e.toString();
      subtasks.removeWhere((e) => e.uuid == 'temp');
      rethrow;
    } finally {
      createSub = false;
      notifyListeners();
    }
  }

  Future<void> addComment({required String content, String? parentId}) async {
    try {
      addCom = true;
      notifyListeners();

      final payload = {'content': content, 'task_id': _task!.uuid};

      if (parentId != null) {
        payload['parent_id'] = parentId;
      }

      await comments.createComment(payload: payload);

      comment = await comments(task!.uuid);
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      addCom = false;
      notifyListeners();
    }
  }

  Future<void> deleteTask() async {
    if (_task == null) return;

    try {
      loading = true;
      notifyListeners();

      await taskDetailUseCase.deleteTask(uuid: _task!.uuid);
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      loading = false;
    }
  }

  Future<void> deleteComment(String uuid) async {
    try {
      await taskDetailUseCase.deleteComment(uuid: uuid);

      comment.removeWhere((e) => e.uuid == uuid);

      if (hasListeners) notifyListeners();
    } catch (e) {
      error = e.toString();
      if (hasListeners) notifyListeners();
    }
  }

  // Future<void> loadSpaceUsers(String spaceUuid) async {
  //   loadingUsers = true;
  //   notifyListeners();

  //   try {
  //     spaceUsers = await users(spaceUuid);
  //     print('đâyyy');
  //   } finally {
  //     loadingUsers = false;
  //     notifyListeners();
  //   }
  // }
  Future<void> loadSpaceUsers(String spaceUuid) async {
    loadingUsers = true;
    notifyListeners();

    try {
      spaceUsers = await users(spaceUuid);
    } catch (e) {
      spaceUsers = [];
      error = e.toString();
    } finally {
      loadingUsers = false;
      notifyListeners();
    }
  }
}
