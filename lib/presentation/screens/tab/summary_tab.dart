import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../generated/app_localizations.dart';
import '../../providers/space_dashboard_provider.dart';
import '../../widgets/donut_painter.dart';
import '../../widgets/legend_item.dart';
import '../../widgets/stat_card.dart';

class SummaryTab extends StatefulWidget {
  final String spaceKey;

  const SummaryTab({super.key, required this.spaceKey});

  @override
  State<SummaryTab> createState() => _SummaryTabState();
}

class _SummaryTabState extends State<SummaryTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SpaceDashboardProvider>().fetch(widget.spaceKey);
    });
  }

  String _formatRelativeTime(String dateString) {
    final DateTime date = DateTime.parse(dateString);
    final Duration difference = DateTime.now().difference(date);
    final t = AppLocalizations.of(context)!;

    if (difference.inDays == 0) return t.time_today;
    if (difference.inDays == 1) return t.time_yesterday;
    if (difference.inDays < 7) return t.time_days_ago(difference.inDays);
    if (difference.inDays < 30) {
      return t.time_weeks_ago((difference.inDays / 7).floor());
    }
    if (difference.inDays < 365) {
      return t.time_months_ago((difference.inDays / 30).floor());
    }
    return t.time_years_ago((difference.inDays / 365).floor());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SpaceDashboardProvider>(
      builder: (_, provider, __) {
        if (provider.loading) {
          return buildSummaryTabSkeleton();
        }

        final data = provider.data;
        if (data == null) return const SizedBox();

        final totalChart = data.chart.fold(0, (sum, e) => sum + e.count);
        final fractions = data.chart
            .map((e) => totalChart > 0 ? e.count / totalChart : 0.0)
            .toList();

        final Map<String, Color> statusColors = {
          'OVERDUE': Colors.grey.shade300,
          'DONE': Colors.green.shade300,
          'IN PROGRESS': Colors.blue.shade300,
          'IN REVIEW': Colors.purple.shade300,
          'TO DO': Colors.orange.shade300,
        };

        final List<Color> chartColors = data.chart.map((item) {
          return statusColors[item.name] ?? Colors.grey.shade300;
        }).toList();

        final List<Widget> legendItems = data.chart.map((item) {
          final color = statusColors[item.name] ?? Colors.grey.shade300;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: LegendItem(
              color: color,
              label: item.name,
              total: item.count,
            ),
          );
        }).toList();
        final t = AppLocalizations.of(context)!;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            icon: Icons.check_circle_outline,
                            color: Colors.green,
                            title:
                                '${data.completedTasks} ${t.completed_tasks}',
                            subtitle: t.last_7_days,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: StatCard(
                            icon: Icons.description_outlined,
                            color: Colors.blue,
                            title: '${data.updatedTasks} ${t.updated_tasks}',
                            subtitle: t.last_7_days,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            icon: Icons.add_circle_outline,
                            color: Colors.purple,
                            title: '${data.createdTasks} ${t.created_tasks}',
                            subtitle: t.last_7_days,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: StatCard(
                            icon: Icons.schedule_outlined,
                            color: Colors.red,
                            title: '${data.overdue} ${t.due_tasks}',
                            subtitle: t.next_7_days,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 10.0, right: 10),
                child: Card(
                  elevation: 1,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.status_overview,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t.status_overview_desc,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: SizedBox(
                            width: 230,
                            height: 230,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(230, 230),
                                  painter: DonutPainter(
                                    colors: chartColors,
                                    fractions: fractions,
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$totalChart',
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      t.total_work_items,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Center(child: Column(children: legendItems)),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 10.0, right: 10),
                child: Card(
                  elevation: 1,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.recent_activity,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t.recent_activity_desc,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: data.activities.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, index) {
                            final activity = data.activities[index];
                            final String initial = activity.createdBy.isNotEmpty
                                ? activity.createdBy[0].toUpperCase()
                                : '?';
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: Colors.blue.shade100,
                                    child: Text(
                                      initial,
                                      style: TextStyle(
                                        color: Colors.blue.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          activity.createdBy,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          activity.content,
                                          style: const TextStyle(fontSize: 15),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _formatRelativeTime(
                                            activity.createdDate,
                                          ), // giả sử field là createdDate kiểu String ISO
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildSummaryTabSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4 stat cards (2 rows × 2)
          Row(
            children: [
              Expanded(child: _skeletonStatCard()),
              const SizedBox(width: 8),
              Expanded(child: _skeletonStatCard()),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _skeletonStatCard()),
              const SizedBox(width: 8),
              Expanded(child: _skeletonStatCard()),
            ],
          ),
          const SizedBox(height: 16),

          // Donut chart + legend card
          Container(
            height: 420,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 140, height: 22, color: Colors.grey.shade300),
                const SizedBox(height: 8),
                Container(width: 220, height: 16, color: Colors.grey.shade300),
                const SizedBox(height: 24),
                Center(
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ...List.generate(
                  3,
                  (_) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 140,
                          height: 16,
                          color: Colors.grey.shade300,
                        ),
                        const Spacer(),
                        Container(
                          width: 60,
                          height: 16,
                          color: Colors.grey.shade300,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Recent activity card
          Container(
            height: 380,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 160, height: 22, color: Colors.grey.shade300),
                const SizedBox(height: 8),
                Container(width: 240, height: 16, color: Colors.grey.shade300),
                const SizedBox(height: 20),
                ...List.generate(
                  3,
                  (_) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 140,
                                height: 18,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                height: 16,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: 100,
                                height: 14,
                                color: Colors.grey.shade300,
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
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _skeletonStatCard() {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon / avatar skeleton
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          const SizedBox(width: 12),

          // Text skeleton
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 70, height: 20, color: Colors.grey.shade300),
              const SizedBox(height: 6),
              Container(width: 90, height: 14, color: Colors.grey.shade300),
            ],
          ),
        ],
      ),
    );
  }
}
