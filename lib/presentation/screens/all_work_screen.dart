import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/helper.dart';
import '../../generated/app_localizations.dart';
import '../providers/task_all_provider.dart';
import '../../domain/entities/task_all_entity.dart';

class AllWorkScreen extends StatefulWidget {
  const AllWorkScreen({super.key});

  @override
  State<AllWorkScreen> createState() => _AllWorkScreenState();
}

class _AllWorkScreenState extends State<AllWorkScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    /// Load lần đầu
    Future.microtask(() {
      context.read<TaskAllProvider>().loadTasks(refresh: true);
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final provider = context.read<TaskAllProvider>();

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      provider.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showStatusBottomSheet() {
    final provider = context.read<TaskAllProvider>();
    final t = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    t.task_filter_status_title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (provider.selectedStatus != null)
                    TextButton(
                      onPressed: () {
                        provider.setStatusFilter(null);
                        Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white, // màu chữ
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(t.common_clear),
                    ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Status list
            ListView(
              shrinkWrap: true,
              children: [
                ...provider.availableStatuses.map((status) {
                  final isSelected = provider.selectedStatus == status;
                  return ListTile(
                    title: Text(
                      status,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: isSelected ? Colors.blue : Colors.black,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: Colors.blue)
                        : null,
                    selected: isSelected,
                    selectedTileColor: Colors.blue.withOpacity(
                      0.08,
                    ), // 👈 nền khi active
                    onTap: () {
                      provider.setStatusFilter(status);
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showDateBottomSheet() {
    final provider = context.read<TaskAllProvider>();
    final t = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    t.task_filter_date_title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (provider.selectedDateFilter != DateFilterOption.all)
                    TextButton(
                      onPressed: () {
                        provider.setDateFilter(DateFilterOption.all);
                        Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.blue.withOpacity(0.4),
                        disabledForegroundColor: Colors.white70,
                      ),
                      child: Text(t.common_clear),
                    ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Date options list
            ListView(
              shrinkWrap: true,
              children: DateFilterOption.values.map((option) {
                final isSelected = provider.selectedDateFilter == option;
                return ListTile(
                  title: Text(
                    option.label,
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: isSelected ? Colors.blue : Colors.black,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: Colors.blue)
                      : null,
                  selected: isSelected,
                  selectedTileColor: Colors.blue.withOpacity(
                    0.08,
                  ), // 👈 màu nền mềm khi active
                  onTap: () {
                    provider.setDateFilter(option);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.all_work_title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: _buildFilterBar(),
        ),
      ),
      body: _buildTaskList(),
    );
  }

  Widget _buildFilterBar() {
    return Consumer<TaskAllProvider>(
      builder: (_, provider, __) {
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildFilterButton(
                  label:
                      provider.selectedStatus ??
                      AppLocalizations.of(context)!.task_filter_status,
                  hasFilter: provider.selectedStatus != null,
                  onTap: _showStatusBottomSheet,
                  onClear: provider.selectedStatus != null
                      ? () => provider.setStatusFilter(null)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildFilterButton(
                  label: provider.selectedDateFilter.label,
                  hasFilter:
                      provider.selectedDateFilter != DateFilterOption.all,
                  onTap: _showDateBottomSheet,
                  onClear: provider.selectedDateFilter != DateFilterOption.all
                      ? () => provider.setDateFilter(DateFilterOption.all)
                      : null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterButton({
    required String label,
    required bool hasFilter,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(
            color: hasFilter ? Colors.blue : Colors.grey.shade300,
            width: hasFilter ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: hasFilter ? Colors.blue.withOpacity(0.05) : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: hasFilter ? FontWeight.w600 : FontWeight.normal,
                  color: hasFilter ? Colors.blue : Colors.grey.shade700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  child: const Icon(Icons.close, size: 16, color: Colors.blue),
                ),
              )
            else
              Icon(
                Icons.arrow_drop_down,
                size: 20,
                color: Colors.grey.shade700,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    final t = AppLocalizations.of(context)!;
    return Consumer<TaskAllProvider>(
      builder: (_, provider, __) {
        if (provider.loading && provider.taskTree.isEmpty) {
          return buildAllWorkSkeleton();
        }

        if (provider.taskTree.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  t.task_empty_title,
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
                if (provider.selectedStatus != null ||
                    provider.selectedDateFilter != DateFilterOption.all) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => provider.clearFilters(),
                    child: Text(t.task_clear_filters),
                  ),
                ],
              ],
            ),
          );
        }

        return ListView.separated(
          controller: _scrollController,
          padding: const EdgeInsets.all(10),
          itemCount: provider.taskTree.length + (provider.loadingMore ? 1 : 0),
          separatorBuilder: (context, index) => const SizedBox(height: 6),
          itemBuilder: (context, index) {
            if (index >= provider.taskTree.length) {
              return const Padding(
                padding: EdgeInsets.all(10),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return TaskTreeItem(task: provider.taskTree[index]);
          },
        );
      },
    );
  }

  Widget buildAllWorkSkeleton() {
    return ListView.separated(
      padding: const EdgeInsets.all(10),
      itemCount: 8,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, __) => Container(
        height: 118,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 240,
                      height: 16,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 20,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 80,
                          height: 20,
                          color: Colors.grey.shade300,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 90,
                          height: 14,
                          color: Colors.grey.shade300,
                        ),
                        const Spacer(),
                        Container(
                          width: 100,
                          height: 14,
                          color: Colors.grey.shade300,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskTreeItem extends StatelessWidget {
  final TaskAllEntity task;
  final int level;

  const TaskTreeItem({super.key, required this.task, this.level = 0});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TaskAllProvider>();
    final color = provider.getColorBySpaceKey(task.spaceKey);
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.only(left: level * 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left border color indicator
                Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      final bool isParent = task.parentId == null;

                      final result =
                          await Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushNamed(
                            '/issues/detail',
                            arguments: {
                              'taskKey': task.key,
                              'taskUuid': task.spaceUuid,
                              'isParent': isParent,
                            },
                          );
                      if (result == true) {
                        context.read<TaskAllProvider>().loadTasks(
                          refresh: true,
                        );
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: color, width: 4),
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          bottomLeft: Radius.circular(12),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              task.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Badges row
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _SpaceBadge(task.key, color),
                                _StatusBadge(task.status),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Bottom info row
                            Row(
                              children: [
                                Icon(
                                  Icons.event,
                                  size: 14,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  task.startDate != null
                                      ? formatDueDate(task.startDate!)
                                      : t.task_no_start_date,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                Text(' - '),
                                Text(
                                  task.dueDate != null
                                      ? formatDueDate(task.dueDate!)
                                      : t.task_no_due_date,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.person_outline,
                                  size: 14,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  task.reporter ?? t.task_unassigned,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (task.children.isNotEmpty) ...[
            const SizedBox(height: 4),
            ...task.children.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: TaskTreeItem(task: c, level: level + 1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SpaceBadge extends StatelessWidget {
  final String text;
  final Color color;

  const _SpaceBadge(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge(this.status);

  Color _getStatusColor() {
    switch (status.toUpperCase()) {
      case 'DONE':
        return Colors.green;
      case 'IN PROGRESS':
        return Colors.blue;
      case 'IN REVIEW':
        return Colors.orange;
      case 'TO DO':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
