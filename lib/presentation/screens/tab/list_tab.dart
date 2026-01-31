import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/helper.dart';
import '../../../domain/entities/task_entity.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../generated/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';

class ListTab extends StatefulWidget {
  final String spaceKey;
  final String spaceUuid;

  const ListTab({super.key, required this.spaceKey, required this.spaceUuid});

  @override
  State<ListTab> createState() => _ListTabState();
}

class _ListTabState extends State<ListTab> {
  final ScrollController _controller = ScrollController();

  /// Lưu trạng thái expand theo uuid
  final Map<String, bool> expandedTasks = {};

  void _guardPermission({
    required BuildContext context,
    required bool allowed,
    required VoidCallback onAllowed,
  }) {
    if (!allowed) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.permission_task_denied),
          ),
        );
      return;
    }
    onAllowed();
  }

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<TaskProvider>().load(widget.spaceKey);
    });

    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    final provider = context.read<TaskProvider>();

    if (_controller.position.pixels >=
            _controller.position.maxScrollExtent - 200 &&
        !provider.loading) {
      provider.load(widget.spaceKey, loadMore: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// ===== BUILD TREE =====
  List<_TaskNode> _buildTaskTree(List<TaskEntity> tasks) {
    final Map<String, List<TaskEntity>> childrenMap = {};
    final List<TaskEntity> roots = [];

    for (final t in tasks) {
      if (t.parentTaskUuid == null) {
        roots.add(t);
      } else {
        childrenMap.putIfAbsent(t.parentTaskUuid!, () => []).add(t);
      }
    }

    final List<_TaskNode> result = [];

    for (final parent in roots) {
      final children = childrenMap[parent.uuid] ?? [];

      result.add(
        _TaskNode(task: parent, level: 0, hasChildren: children.isNotEmpty),
      );

      final isExpanded = expandedTasks[parent.uuid] ?? true;

      if (isExpanded) {
        for (final child in children) {
          result.add(_TaskNode(task: child, level: 1, hasChildren: false));
        }
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (_, provider, __) {
        final flatList = _buildTaskTree(provider.tasks);

        if (provider.loading && provider.tasks.isEmpty) {
          return buildListTabSkeleton();
        }
        final t = AppLocalizations.of(context)!;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: Column(
            children: [
              /// HEADER
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    Text(
                      t.list_task_title,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      // 'Total: ${provider.total}',
                      t.list_task_total(provider.total),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              /// LIST
              Expanded(
                child: ListView.builder(
                  controller: _controller,
                  padding: const EdgeInsets.all(4),
                  itemCount: flatList.length + (provider.loading ? 1 : 0),
                  itemBuilder: (_, index) {
                    if (index == flatList.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final node = flatList[index];
                    return _buildTaskCard(node);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// ===== CARD =====
  Widget _buildTaskCard(_TaskNode node) {
    final task = node.task;
    final isExpanded = expandedTasks[task.uuid] ?? true;

    final authUser = context.read<AuthProvider>().currentUser;
    final canOpen = canOpenTask(task: task, currentUser: authUser!);

    return Container(
      margin: EdgeInsets.only(left: node.level * 24),
      child: Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ===== HEADER ROW =====
              Row(
                children: [
                  /// Expand
                  if (node.hasChildren)
                    InkWell(
                      onTap: () {
                        setState(() {
                          expandedTasks[task.uuid] = !isExpanded;
                        });
                      },
                      child: Icon(
                        isExpanded ? Icons.expand_more : Icons.chevron_right,
                        size: 24,
                        color: Colors.grey.shade600,
                      ),
                    )
                  else
                    const SizedBox(width: 24),

                  _typeChip(task.taskType),
                  const SizedBox(width: 4),

                  Text(
                    task.key,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),

                  const Spacer(),

                  /// ===== STATUS =====
                  Opacity(
                    opacity: canOpen ? 1 : 0.4,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: canOpen
                          ? () {
                              _showStatusPicker(context, task.status, (
                                newStatus,
                              ) async {
                                final provider = context.read<TaskProvider>();
                                try {
                                  await provider.updateStatus(
                                    task: task,
                                    newStatus: newStatus,
                                  );
                                } catch (_) {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.task_update_status_failed,
                                        ),
                                      ),
                                    );
                                }
                              });
                            }
                          : null,
                      child: _buildStatusChip(task),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              /// ===== TITLE (OPEN DETAIL) =====
              InkWell(
                onTap: () {
                  _guardPermission(
                    context: context,
                    allowed: canOpen,
                    onAllowed: () async {
                      final bool isParent = task.parentTaskUuid == null;

                      final result =
                          await Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushNamed(
                            '/issues/detail',
                            arguments: {
                              'taskKey': task.key,
                              'taskUuid': widget.spaceUuid,
                              'isParent': isParent,
                            },
                          );

                      if (result == true) {
                        context.read<TaskProvider>().load(widget.spaceKey);
                      }
                    },
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(left: 32),
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 14,
                      color: canOpen ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              /// ===== FOOTER =====
              Padding(
                padding: const EdgeInsets.only(left: 32),
                child: Wrap(
                  spacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (task.dueDateOnly.isNotEmpty)
                      _dueDate(task.dueDateOnly, task.isOverdue),
                    _assignees(task.assignees),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ===== UI PARTS =====
  ///
  Widget _buildStatusChip(TaskEntity task) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: getStatusColor(task.status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: getStatusColor(task.status)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            getStatusLabel(task.status, context),
            style: TextStyle(
              fontSize: 12,
              color: getStatusColor(task.status),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 2),
          const Icon(Icons.keyboard_arrow_down, size: 16),
        ],
      ),
    );
  }

  Widget _typeChip(String type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue.shade400,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        type,
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }

  Widget _assignees(List<UserEntity> assignees) {
    if (assignees.isEmpty) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person_outline, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Text(
            AppLocalizations.of(context)!.task_unassigned,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      );
    }

    final visibleUsers = assignees.take(3).toList();
    final remaining = assignees.length - visibleUsers.length;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        /// Avatars stack
        SizedBox(
          width: 20.0 + (visibleUsers.length - 1) * 14,
          height: 20,
          child: Stack(
            children: [
              for (int i = 0; i < visibleUsers.length; i++)
                Positioned(left: i * 14.0, child: _userAvatar(visibleUsers[i])),
            ],
          ),
        ),

        /// +N nếu còn người
        if (remaining > 0) ...[
          const SizedBox(width: 6),
          Text(
            '+$remaining',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  Widget _userAvatar(UserEntity user) {
    final initials = user.username.isNotEmpty
        ? user.username.substring(0, 2).toUpperCase()
        : '?';

    return CircleAvatar(
      radius: 10,
      backgroundColor: Colors.grey.shade200,
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _dueDate(String date, bool overdue) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.event, size: 14, color: Colors.grey),
        const SizedBox(width: 4),
        Text(date, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
      ],
    );
  }

  Future<void> _showStatusPicker(
    BuildContext context,
    TaskStatus currentStatus,
    Function(TaskStatus) onSelected,
  ) {
    return showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: TaskStatus.values.map((status) {
              final isSelected = status == currentStatus;

              return ListTile(
                leading: Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color: getStatusColor(status),
                ),
                title: Text(
                  getStatusLabel(status, context),
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onSelected(status);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget buildListTabSkeleton() {
    return Column(
      children: [
        // Header
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(width: 80, height: 16, color: Colors.grey.shade300),
              Container(width: 100, height: 16, color: Colors.grey.shade300),
            ],
          ),
        ),

        // List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: 10,
            itemBuilder: (_, __) => _skeletonTaskCard(),
          ),
        ),
      ],
    );
  }

  Widget _skeletonTaskCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.grey.shade200,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Container(width: 24, height: 24, color: Colors.grey.shade300),
                const SizedBox(width: 8),
                Container(width: 60, height: 20, color: Colors.grey.shade300),
                const SizedBox(width: 8),
                Container(width: 70, height: 18, color: Colors.grey.shade300),
                const Spacer(),
                Container(width: 90, height: 28, color: Colors.grey.shade300),
              ],
            ),
            const SizedBox(height: 12),

            // Title
            Container(
              width: double.infinity,
              height: 18,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 12),

            // Footer
            Row(
              children: [
                Container(width: 100, height: 16, color: Colors.grey.shade300),
                const Spacer(),
                Container(width: 140, height: 20, color: Colors.grey.shade300),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ===== NODE MODEL =====
class _TaskNode {
  final TaskEntity task;
  final int level;
  final bool hasChildren;

  _TaskNode({
    required this.task,
    required this.level,
    required this.hasChildren,
  });
}
