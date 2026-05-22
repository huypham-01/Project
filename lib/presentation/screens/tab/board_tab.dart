import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/helper.dart';
import '../../../domain/entities/task_entity.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../generated/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';

class BoardTab extends StatefulWidget {
  final String spaceKey;
  final String spaceUuid;

  const BoardTab({super.key, required this.spaceKey, required this.spaceUuid});

  @override
  State<BoardTab> createState() => _BoardTabState();
}

class _BoardTabState extends State<BoardTab> {
  final PageController _pageController = PageController(viewportFraction: 0.82);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<TaskProvider>().load(widget.spaceKey);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (_, provider, __) {
        final tasks = provider.tasks;
        final columns = _buildColumns(tasks);

        return PageView.builder(
          controller: _pageController,
          physics: const PageScrollPhysics(),
          padEnds: false,
          itemCount: columns.length,
          itemBuilder: (_, index) {
            final column = columns[index];
            final isFirst = index == 0;
            final isLast = index == columns.length - 1;

            return Padding(
              padding: EdgeInsets.only(
                left: isFirst ? 12.0 : 8.0,
                right: isLast ? 12.0 : 8.0,
                top: 12.0,
                bottom: 12.0,
              ),
              child: _buildColumn(column, index),
            );
          },
        );
      },
    );
  }

  List<_BoardColumn> _buildColumns(List<TaskEntity> tasks) {
    final t = AppLocalizations.of(context)!;
    return [
      _buildColumnByStatus(TaskStatus.todo, t.task_status_todo, tasks),
      _buildColumnByStatus(
        TaskStatus.inProgress,
        t.task_status_in_progress,
        tasks,
      ),
      _buildColumnByStatus(TaskStatus.inReview, t.task_status_in_review, tasks),
      _buildColumnByStatus(TaskStatus.done, t.task_status_done, tasks),
    ];
  }

  _BoardColumn _buildColumnByStatus(
    TaskStatus status,
    String title,
    List<TaskEntity> tasks,
  ) {
    final parents = tasks.where(
      (t) => t.status == status && t.parentTaskUuid == null,
    );

    final childrenMap = <String, List<TaskEntity>>{};
    for (final t in tasks) {
      if (t.parentTaskUuid != null) {
        childrenMap.putIfAbsent(t.parentTaskUuid!, () => []).add(t);
      }
    }

    final List<_BoardItem> items = [];
    for (final parent in parents) {
      items.add(_BoardItem(task: parent, level: 0));
      final children = childrenMap[parent.uuid] ?? [];
      for (final child in children) {
        items.add(_BoardItem(task: child, level: 1));
      }
    }

    return _BoardColumn(title: title, items: items);
  }

  Widget _buildColumn(_BoardColumn column, int columnIndex) {
    final items = column.items;
    final isEmpty = items.isEmpty;
    final shouldScroll = items.length > 3;
    final isFirstColumn = columnIndex == 0;
    final t = AppLocalizations.of(context)!;

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Text(
            '${column.title} (${items.length})',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );

    final footer = Padding(
      padding: const EdgeInsets.all(10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Chỉ To Do mới có Create
          if (isFirstColumn)
            InkWell(
              // onTap: () async {
              //   print('Create new task: ${widget.spaceUuid}');
              // },
              onTap: () async {
                try {
                  await context.read<TaskProvider>().createTodoTask(
                    widget.spaceUuid,
                    null,
                  );
                } catch (e) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(t.task_create_failed)));
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, color: Colors.blue, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    t.common_create,
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(), // giữ layout footer
          // chỗ này sau này bạn có thể thêm icon khác
          // const Icon(Icons.attach_file_outlined, color: Colors.blue, size: 18),
        ],
      ),
    );

    final emptyState = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.now_widgets_outlined,
            size: 56,
            color: Colors.blueAccent,
          ),
          const SizedBox(height: 12),
          Text(
            t.empty_work_title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t.empty_work_description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );

    final taskList = ListView.builder(
      shrinkWrap: true,
      physics: shouldScroll
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      itemCount: items.length,
      itemBuilder: (_, index) => _TaskCard(
        item: items[index],
        spaceUuid: widget.spaceUuid,
        spaceKey: widget.spaceKey,
      ),
    );

    return Align(
      alignment: Alignment.topCenter,
      child: LayoutBuilder(
        builder: (_, __) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                if (isEmpty)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 200),
                    child: Center(
                      child: isFirstColumn
                          ? emptyState
                          : const SizedBox.shrink(),
                    ),
                  )
                else if (shouldScroll)
                  Expanded(child: taskList)
                else
                  taskList,
                const Divider(height: 1),
                footer,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final _BoardItem item;
  final String spaceUuid;
  final String spaceKey;

  const _TaskCard({
    required this.item,
    required this.spaceUuid,
    required this.spaceKey,
  });

  Future<void> _handleTap(BuildContext context) async {
    final task = item.task;
    final authUser = context.read<AuthProvider>().currentUser;
    final canOpen = canOpenTask(task: task, currentUser: authUser!);

    if (!canOpen) {
      final messenger = ScaffoldMessenger.of(context);

      messenger.clearSnackBars(); // 🔥 xoá hết snackbar đang hiển thị
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.permission_task_denied),
        ),
      );
      return;
    }

    final bool isParent = task.parentTaskUuid == null;

    final result = await Navigator.of(context, rootNavigator: true).pushNamed(
      '/issues/detail',
      arguments: {
        'taskKey': task.key,
        'taskUuid': spaceUuid,
        'isParent': isParent,
      },
    );

    if (result == true) {
      context.read<TaskProvider>().load(spaceKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = item.task;

    return InkWell(
      onTap: () => _handleTap(context),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(10),
        margin: EdgeInsets.only(bottom: 5, left: item.level * 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.event, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      task.dueDateTime != null
                          ? task.dueDateOnly
                          : AppLocalizations.of(context)!.task_no_due_date,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                _assignees(task.assignees, context),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==== ASSIGNEES UI giữ nguyên ====
  Widget _assignees(List<UserEntity> assignees, BuildContext context) {
    if (assignees.isEmpty) {
      return Text(
        AppLocalizations.of(context)!.task_unassigned,
        style: const TextStyle(fontSize: 13, color: Colors.grey),
      );
    }

    final visible = assignees.take(3).toList();
    final remaining = assignees.length - visible.length;

    return Row(
      children: [
        SizedBox(
          width: 20 + (visible.length - 1) * 14,
          height: 20,
          child: Stack(
            children: [
              for (int i = 0; i < visible.length; i++)
                Positioned(left: i * 14, child: _avatar(visible[i])),
            ],
          ),
        ),
        if (remaining > 0) ...[
          const SizedBox(width: 6),
          Text(
            '+$remaining',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ],
    );
  }

  Widget _avatar(UserEntity user) {
    final initials = user.username.isNotEmpty
        ? user.username.substring(0, 2).toUpperCase()
        : '?';

    return CircleAvatar(
      radius: 10,
      backgroundColor: Colors.blue.shade200,
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
    );
  }
}

class _BoardColumn {
  final String title;
  final List<_BoardItem> items;

  _BoardColumn({required this.title, required this.items});
}

class _BoardItem {
  final TaskEntity task;
  final int level;

  _BoardItem({required this.task, required this.level});
}
