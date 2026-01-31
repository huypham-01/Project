import 'package:flutter/material.dart';
import 'dart:math';

class GanttTask {
  final String uuid;
  final String title;
  final String key;
  final DateTime startDate;
  final DateTime dueDate;
  final String? taskTypeId;
  final String? spaceId;
  final String? parentid;

  GanttTask({
    required this.uuid,
    required this.title,
    required this.key,
    required this.startDate,
    required this.dueDate,
    this.taskTypeId,
    this.spaceId,
    this.parentid,
  });

  double get progress {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 0.0;
    if (now.isAfter(dueDate)) return 1.0;
    final total = dueDate.difference(startDate).inDays;
    final elapsed = now.difference(startDate).inDays;
    return total > 0 ? (elapsed / total).clamp(0.0, 1.0) : 0.0;
  }

  int get duration => dueDate.difference(startDate).inDays + 1;
}

class TaskNode {
  final GanttTask task;
  final List<TaskNode> children;
  bool isExpanded;
  int level;

  TaskNode({
    required this.task,
    this.children = const [],
    this.isExpanded = true,
    this.level = 0,
  });
}

class GanttChartPage extends StatefulWidget {
  const GanttChartPage({super.key});

  @override
  State<GanttChartPage> createState() => _GanttChartPageState();
}

class _GanttChartPageState extends State<GanttChartPage> {
  final ScrollController _horizontalController = ScrollController();
  final ScrollController _leftVerticalController = ScrollController();
  final ScrollController _rightVerticalController = ScrollController();
  bool _isLeftPanelExpanded = true;

  // Map để track trạng thái expanded của từng task
  final Map<String, bool> _expandedState = {};

  @override
  void initState() {
    super.initState();
    _leftVerticalController.addListener(_syncLeftToRight);
    _rightVerticalController.addListener(_syncRightToLeft);
  }

  void _syncLeftToRight() {
    if (_leftVerticalController.hasClients &&
        _rightVerticalController.hasClients) {
      if (_rightVerticalController.offset != _leftVerticalController.offset) {
        _rightVerticalController.jumpTo(_leftVerticalController.offset);
      }
    }
  }

  void _syncRightToLeft() {
    if (_rightVerticalController.hasClients &&
        _leftVerticalController.hasClients) {
      if (_leftVerticalController.offset != _rightVerticalController.offset) {
        _leftVerticalController.jumpTo(_rightVerticalController.offset);
      }
    }
  }

  @override
  void dispose() {
    _leftVerticalController.removeListener(_syncLeftToRight);
    _rightVerticalController.removeListener(_syncRightToLeft);
    _horizontalController.dispose();
    _leftVerticalController.dispose();
    _rightVerticalController.dispose();
    super.dispose();
  }

  DateTime _getEarliestStartDate(List<GanttTask> tasks) {
    if (tasks.isEmpty) return DateTime.now();
    return tasks
        .map((t) => t.startDate)
        .reduce((a, b) => a.isBefore(b) ? a : b);
  }

  DateTime _getLatestEndDate(List<GanttTask> tasks) {
    if (tasks.isEmpty) return DateTime.now();
    return tasks.map((t) => t.dueDate).reduce((a, b) => a.isAfter(b) ? a : b);
  }

  // Xây dựng cây task hierarchy
  List<TaskNode> _buildTaskTree(List<GanttTask> tasks) {
    final Map<String, TaskNode> taskMap = {};
    final List<TaskNode> rootTasks = [];

    // Tạo nodes cho tất cả tasks
    for (var task in tasks) {
      taskMap[task.uuid] = TaskNode(
        task: task,
        children: [],
        isExpanded: _expandedState[task.uuid] ?? true,
        level: 0,
      );
    }

    // Xây dựng cây và tính level
    for (var task in tasks) {
      final node = taskMap[task.uuid]!;

      if (task.parentid == null || !taskMap.containsKey(task.parentid)) {
        rootTasks.add(node);
      } else {
        final parent = taskMap[task.parentid];
        if (parent != null) {
          parent.children.add(node);
          node.level = parent.level + 1;
        }
      }
    }

    return rootTasks;
  }

  // Flatten tree thành list để hiển thị
  List<TaskNode> _flattenTaskTree(List<TaskNode> tree) {
    final List<TaskNode> result = [];

    void traverse(TaskNode node) {
      result.add(node);
      if (node.isExpanded && node.children.isNotEmpty) {
        for (var child in node.children) {
          traverse(child);
        }
      }
    }

    for (var node in tree) {
      traverse(node);
    }

    return result;
  }

  void _toggleExpanded(String taskId) {
    setState(() {
      _expandedState[taskId] = !(_expandedState[taskId] ?? true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = [
      GanttTask(
        uuid: "parent-1",
        title: "Design Phase",
        key: "API-0001",
        startDate: DateTime(2025, 12, 1),
        dueDate: DateTime(2025, 12, 18),
        taskTypeId: "55389979-2edb-4044-b83e-dab7279148b7",
        parentid: null,
      ),
      GanttTask(
        uuid: "child-1-1",
        title: "Design UI/UX",
        key: "API-0001.1",
        startDate: DateTime(2025, 12, 1),
        dueDate: DateTime(2025, 12, 8),
        taskTypeId: "55389979-2edb-4044-b83e-dab7279148b7",
        parentid: "parent-1",
      ),
      GanttTask(
        uuid: "child-1-2",
        title: "Design Mockups",
        key: "API-0001.2",
        startDate: DateTime(2025, 12, 9),
        dueDate: DateTime(2025, 12, 18),
        taskTypeId: "55389979-2edb-4044-b83e-dab7279148b7",
        parentid: "parent-1",
      ),
      GanttTask(
        uuid: "parent-2",
        title: "Development Phase",
        key: "API-0002",
        startDate: DateTime(2025, 12, 6),
        dueDate: DateTime(2025, 12, 25),
        taskTypeId: "55389979-2edb-4044-b83e-dab7279148b7",
        parentid: null,
      ),
      GanttTask(
        uuid: "child-2-1",
        title: "Backend Development",
        key: "API-0002.1",
        startDate: DateTime(2025, 12, 6),
        dueDate: DateTime(2025, 12, 18),
        taskTypeId: "55389979-2edb-4044-b83e-dab7279148b7",
        parentid: "parent-2",
      ),
      GanttTask(
        uuid: "child-2-2",
        title: "Frontend Development",
        key: "API-0002.2",
        startDate: DateTime(2025, 12, 10),
        dueDate: DateTime(2025, 12, 20),
        taskTypeId: "55389979-2edb-4044-b83e-dab7279148b7",
        parentid: "parent-2",
      ),
      GanttTask(
        uuid: "child-2-3",
        title: "Integration",
        key: "API-0002.3",
        startDate: DateTime(2025, 12, 21),
        dueDate: DateTime(2025, 12, 25),
        taskTypeId: "55389979-2edb-4044-b83e-dab7279148b7",
        parentid: "parent-2",
      ),
      GanttTask(
        uuid: "parent-3",
        title: "Testing & QA",
        key: "API-0003",
        startDate: DateTime(2025, 12, 15),
        dueDate: DateTime(2025, 12, 22),
        taskTypeId: "55389979-2edb-4044-b83e-dab7279148b7",
        parentid: null,
      ),
      GanttTask(
        uuid: "single-task",
        title: "Deployment",
        key: "API-0004",
        startDate: DateTime(2025, 12, 23),
        dueDate: DateTime(2025, 12, 27),
        taskTypeId: "55389979-2edb-4044-b83e-dab7279148b7",
        parentid: null,
      ),
    ];

    final taskTree = _buildTaskTree(tasks);
    final flattenedTasks = _flattenTaskTree(taskTree);

    final autoStartDate = _getEarliestStartDate(tasks);
    final autoEndDate = _getLatestEndDate(tasks);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                // Left Panel - Task Info
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: _isLeftPanelExpanded ? 250 : 85,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      right: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header with toggle button
                      Container(
                        height: 45,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          border: Border(
                            bottom: BorderSide(color: Colors.grey.shade200),
                          ),
                        ),
                        child: Row(
                          children: [
                            if (_isLeftPanelExpanded)
                              const Expanded(
                                child: Text(
                                  'Task',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            IconButton(
                              icon: Icon(
                                _isLeftPanelExpanded
                                    ? Icons.chevron_left
                                    : Icons.chevron_right,
                                color: Colors.black54,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isLeftPanelExpanded = !_isLeftPanelExpanded;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      // Task List
                      Expanded(
                        child: ListView.builder(
                          controller: _leftVerticalController,
                          itemCount: flattenedTasks.length,
                          itemBuilder: (context, index) {
                            final node = flattenedTasks[index];
                            final hasChildren = node.children.isNotEmpty;
                            return _buildTaskRow(
                              node.task,
                              _isLeftPanelExpanded,
                              node.level,
                              hasChildren,
                              node.isExpanded,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Right Panel - Timeline
                Expanded(
                  child: GanttTimeline(
                    taskNodes: flattenedTasks,
                    startDate: autoStartDate,
                    endDate: autoEndDate,
                    horizontalController: _horizontalController,
                    verticalController: _rightVerticalController,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskRow(
    GanttTask task,
    bool isExpanded,
    int level,
    bool hasChildren,
    bool isNodeExpanded,
  ) {
    final indentWidth = level * 20.0;

    return Container(
      height: 50,
      padding: EdgeInsets.only(
        left: isExpanded ? (16.0 + indentWidth) : 0,
        right: isExpanded ? 16 : 0,
        top: 8,
        bottom: 8,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
        color: level > 0 ? Colors.grey.withOpacity(0.02) : Colors.transparent,
      ),
      child: isExpanded
          ? Row(
              children: [
                // Expand/Collapse icon cho parent tasks
                if (hasChildren)
                  GestureDetector(
                    onTap: () => _toggleExpanded(task.uuid),
                    child: Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      child: Icon(
                        isNodeExpanded
                            ? Icons.keyboard_arrow_down
                            : Icons.keyboard_arrow_right,
                        size: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 24),

                const SizedBox(width: 8),

                // Task info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: hasChildren
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: hasChildren ? Colors.black : Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Flexible(
                        child: Text(
                          task.key,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  task.key,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.blue,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
    );
  }
}

class GanttTimeline extends StatelessWidget {
  final List<TaskNode> taskNodes;
  final DateTime startDate;
  final DateTime endDate;
  final ScrollController horizontalController;
  final ScrollController verticalController;

  const GanttTimeline({
    super.key,
    required this.taskNodes,
    required this.startDate,
    required this.endDate,
    required this.horizontalController,
    required this.verticalController,
  });

  @override
  Widget build(BuildContext context) {
    final totalDays = endDate.difference(startDate).inDays + 1;
    final dayWidth = 40.0;
    final now = DateTime.now();

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: horizontalController,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: totalDays * dayWidth,
                child: Column(
                  children: [
                    // Date Header
                    Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        border: Border(
                          bottom: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                      child: Row(
                        children: List.generate(totalDays, (index) {
                          final date = startDate.add(Duration(days: index));
                          final isToday =
                              date.year == now.year &&
                              date.month == now.month &&
                              date.day == now.day;
                          final isWeekend =
                              date.weekday == 6 || date.weekday == 7;

                          return Container(
                            width: dayWidth,
                            decoration: BoxDecoration(
                              color: isToday
                                  ? Colors.blue.withOpacity(0.1)
                                  : Colors.transparent,
                              border: Border(
                                right: BorderSide(
                                  color: Colors.grey.shade200,
                                  width: 0.5,
                                ),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _getWeekdayShort(date.weekday),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isWeekend
                                        ? Colors.red[300]
                                        : Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isToday
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isToday
                                        ? Colors.blue
                                        : isWeekend
                                        ? Colors.red[300]
                                        : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),

                    // Task Bars
                    Expanded(
                      child: SingleChildScrollView(
                        controller: verticalController,
                        child: Column(
                          children: taskNodes.map((node) {
                            return _buildTaskBar(
                              node.task,
                              totalDays,
                              dayWidth,
                              node.children.isNotEmpty,
                              node.level,
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskBar(
    GanttTask task,
    int totalDays,
    double dayWidth,
    bool isParent,
    int level,
  ) {
    final offset = max(task.startDate.difference(startDate).inDays, 0);
    final barLength = max(
      task.dueDate.difference(task.startDate).inDays + 1,
      1,
    );

    final colors = [
      Colors.blue,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
    ];
    final taskColor = colors[task.title.hashCode.abs() % colors.length];

    return Container(
      height: 50,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
        color: level > 0 ? Colors.grey.withOpacity(0.02) : Colors.transparent,
      ),
      child: Stack(
        children: [
          // Background grid
          Row(
            children: List.generate(
              totalDays,
              (index) => Container(
                width: dayWidth,
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: Colors.grey.shade100, width: 0.5),
                  ),
                ),
              ),
            ),
          ),
          // Task bar
          Positioned(
            left: offset * dayWidth,
            top: 12,
            child: Container(
              width: barLength * dayWidth - 4,
              height: 30,
              child: Stack(
                children: [
                  // Background bar
                  Container(
                    decoration: BoxDecoration(
                      color: isParent
                          ? taskColor.withOpacity(0.25)
                          : taskColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isParent
                            ? taskColor.withOpacity(0.5)
                            : taskColor.withOpacity(0.3),
                        width: isParent ? 2 : 1,
                      ),
                    ),
                  ),
                  // Progress bar
                  if (!isParent)
                    FractionallySizedBox(
                      widthFactor: task.progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: taskColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  // Task info overlay
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${task.duration}d',
                            style: TextStyle(
                              fontSize: 11,
                              color: (task.progress > 0.5 && !isParent)
                                  ? Colors.white
                                  : taskColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (barLength * dayWidth > 100 && !isParent)
                          Text(
                            '${(task.progress * 100).toInt()}%',
                            style: TextStyle(
                              fontSize: 10,
                              color: task.progress > 0.5
                                  ? Colors.white70
                                  : Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getWeekdayShort(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
}
