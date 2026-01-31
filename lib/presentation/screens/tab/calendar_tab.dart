import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/constants/helper.dart';
import '../../../domain/entities/task_entity.dart';
import '../../../generated/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/task_provider.dart';

class CalendarTab extends StatefulWidget {
  final String spaceKey;
  final String spaceUuid;

  const CalendarTab({
    super.key,
    required this.spaceKey,
    required this.spaceUuid,
  });

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  Map<DateTime, List<TaskEntity>> _tasksPerDay = {};
  List<TaskEntity> _selectedTasks = [];

  DateTime _focusedDay = DateTime.now();
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<TaskProvider>().load(widget.spaceKey);
    });

    final now = DateTime.now();
    _selectedDay = DateTime.utc(now.year, now.month, now.day);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final locale = context.read<LanguageProvider>().locale;
    final localeKey = locale.countryCode == null
        ? locale.languageCode
        : '${locale.languageCode}_${locale.countryCode}';

    initializeDateFormatting(localeKey, null);
  }

  // ================== TASK ADAPTER ==================
  Map<DateTime, List<TaskEntity>> _buildTasksPerDay(List<TaskEntity> tasks) {
    final Map<DateTime, List<TaskEntity>> result = {};

    for (final task in tasks) {
      final due = task.dueDateTime;
      if (due == null) continue;

      final day = DateTime.utc(due.year, due.month, due.day);
      result.putIfAbsent(day, () => []);
      result[day]!.add(task);
    }

    return result;
  }

  List<TaskEntity> _getTasksForDay(DateTime day) {
    final normalized = DateTime.utc(day.year, day.month, day.day);
    return _tasksPerDay[normalized] ?? [];
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    final normalized = DateTime.utc(
      selectedDay.year,
      selectedDay.month,
      selectedDay.day,
    );

    if (!isSameDay(_selectedDay, normalized)) {
      setState(() {
        _selectedDay = normalized;
        _focusedDay = focusedDay;
        _selectedTasks = _getTasksForDay(_selectedDay);
      });
    }
  }

  void _onTodayPressed() {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);

    setState(() {
      _selectedDay = today;
      _focusedDay = today;
      _selectedTasks = _getTasksForDay(today);
    });
  }

  void _previousMonth() {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final locale = context.watch<LanguageProvider>().locale;

    _tasksPerDay = _buildTasksPerDay(taskProvider.tasks);
    _selectedTasks = _getTasksForDay(_selectedDay);

    final localeKey = locale.countryCode == null
        ? locale.languageCode
        : '${locale.languageCode}_${locale.countryCode}';

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SizedBox(
            height: 420,
            child: Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              child: Column(
                children: [
                  _buildHeader(localeKey),
                  Expanded(
                    child: TableCalendar(
                      locale: localeKey,
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      focusedDay: _focusedDay,
                      calendarFormat: CalendarFormat.month,
                      startingDayOfWeek: StartingDayOfWeek.sunday,
                      headerVisible: false,
                      selectedDayPredicate: (day) =>
                          isSameDay(_selectedDay, day),
                      onDaySelected: _onDaySelected,
                      availableGestures: AvailableGestures.horizontalSwipe,
                      eventLoader: (day) =>
                          _getTasksForDay(day).isNotEmpty ? [1] : [],
                      calendarStyle: CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                        selectedDecoration: const BoxDecoration(
                          color: Color(0xFF387FF9),
                          shape: BoxShape.circle,
                        ),
                        markerDecoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildTaskList(),
        ],
      ),
    );
  }

  // ================== HEADER ==================
  Widget _buildHeader(String localeKey) {
    final t = AppLocalizations.of(context)!;
    final formattedMonth = DateFormat.yMMMM(localeKey).format(_focusedDay);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 26),
            onPressed: _previousMonth,
          ),
          Expanded(
            child: Center(
              child: Text(
                formattedMonth,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, size: 26),
            onPressed: _nextMonth,
          ),
          TextButton(
            onPressed: _onTodayPressed,
            child: Text(
              t.today,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================== TASK LIST ==================
  Widget _buildTaskList() {
    final t = AppLocalizations.of(context)!;

    if (_selectedTasks.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(Icons.not_interested, size: 72, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              t.calendar_empty_title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              t.calendar_empty_description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: List.generate(_selectedTasks.length, (index) {
          final task = _selectedTasks[index];

          return InkWell(
            onTap: () async {
              final authUser = context.read<AuthProvider>().currentUser!;
              if (!canOpenTask(task: task, currentUser: authUser)) {
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(content: Text(t.permission_task_denied)),
                  );
                return;
              }

              await Navigator.of(context, rootNavigator: true).pushNamed(
                '/issues/detail',
                arguments: {
                  'taskKey': task.key,
                  'taskUuid': widget.spaceUuid,
                  'isParent': task.parentTaskUuid == null,
                },
              );

              context.read<TaskProvider>().load(widget.spaceKey);
            },
            child: ListTile(
              title: Text(task.title),
              subtitle: Text(task.key),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        }),
      ),
    );
  }
}
