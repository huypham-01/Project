import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import '../../generated/app_localizations.dart';
import '../providers/ranking_provider.dart';
import '../../domain/entities/dashboard_entity.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? selectedProjectId;
  int selectedMonth = 0;
  final int currentYear = 2026;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadDashboard());
  }

  Future<void> _loadDashboard() async {
    final provider = context.read<RankingProvider>();
    await provider.loadDashboard();
  }

  Future<void> _applyFilters() async {
    final provider = context.read<RankingProvider>();

    await provider.applyFilters(
      spaceId: selectedProjectId ?? 'all',
      month: selectedMonth == 0 ? 'all' : selectedMonth.toString(),
      year: currentYear.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Consumer<RankingProvider>(
          builder: (context, provider, child) {
            if (provider.loading) return buildSkeletonLoading();

            if (provider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(provider.error!),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadDashboard,
                      child: Text(t.home_retry),
                    ),
                  ],
                ),
              );
            }

            if (provider.dashboard == null) {
              return Center(child: Text(t.home_no_dashboard_data));
            }

            final dashboard = provider.dashboard!;

            return RefreshIndicator(
              onRefresh: _loadDashboard,
              backgroundColor: Colors.white,
              color: Colors.black26,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildKPIHeader(dashboard.stats),
                    const SizedBox(height: 12),
                    _buildStatusCardsGrid(dashboard.stats),
                    const SizedBox(height: 12),
                    _buildFiltersCard(dashboard.projects),
                    const SizedBox(height: 12),
                    _buildProjectDistributionCard(dashboard.pieData),
                    const SizedBox(height: 12),
                    _buildTaskDistributionCard(dashboard.completionChart),
                    const SizedBox(height: 12),
                    _buildPointsHistoryCard(dashboard.logs, dashboard.stats),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildKPIHeader(RankingStatsEntity stats) {
    final t = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 111, 133, 171),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(255, 119, 149, 240).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.emoji_events,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.home_kpi_points,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  '${stats.currentPoints}/100',
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 20),
        ],
      ),
    );
  }

  Widget _buildStatusCardsGrid(RankingStatsEntity stats) {
    final t = AppLocalizations.of(context)!;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                icon: Icons.check_circle,
                iconColor: Colors.green,
                title: t.home_status_done,
                count: '${stats.done}',
                gradient: [Colors.green.shade50, Colors.green.shade100],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatusCard(
                icon: Icons.error,
                iconColor: Colors.red,
                title: t.home_status_overdue,
                count: '${stats.overdue}',
                gradient: [Colors.red.shade50, Colors.red.shade100],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                icon: Icons.schedule,
                iconColor: Colors.orange,
                title: t.home_status_not_started,
                count: '${stats.notStarted}',
                gradient: [Colors.orange.shade50, Colors.orange.shade100],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatusCard(
                icon: Icons.assignment,
                iconColor: const Color(0xFF4169E1),
                title: t.home_status_total,
                count: '${stats.total}',
                gradient: [Colors.blue.shade50, Colors.blue.shade100],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String count,
    required List<Color> gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withOpacity(0.1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 0),
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 24,
                    color: iconColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersCard(List<RankingProjectEntity> projects) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final selectedProject = projects
        .where((p) => p.id == selectedProjectId)
        .cast<RankingProjectEntity?>()
        .firstOrNull;
    final t = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4169E1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.filter_list,
                  color: Color(0xFF4169E1),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                t.home_filters,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            t.home_project,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _showProjectPicker(projects),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(selectedProject?.name ?? t.home_all_projects),
                  Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            t.home_month,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: _showMonthPicker,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedMonth == 0
                        ? t.common_all
                        : months[selectedMonth - 1],
                    style: const TextStyle(fontSize: 15),
                  ),
                  Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSheetHeader(String title) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1),
      ],
    );
  }

  Widget _buildSelectableTile({
    required String title,
    String? subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF4169E1).withOpacity(0.08) : null,
          border: Border(
            left: BorderSide(
              color: selected ? const Color(0xFF4169E1) : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ],
              ),
            ),
            if (selected) const Icon(Icons.check, color: Color(0xFF4169E1)),
          ],
        ),
      ),
    );
  }

  void _showProjectPicker(List<RankingProjectEntity> projects) {
    final t = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.6,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            builder: (_, scrollController) {
              return Column(
                children: [
                  _buildBottomSheetHeader(t.home_select_project),

                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: projects.length + 1,
                      itemBuilder: (context, index) {
                        // All projects
                        if (index == 0) {
                          final isSelected = selectedProjectId == null;
                          return _buildSelectableTile(
                            title: t.home_all_projects,
                            subtitle: t.home_show_all_projects,
                            selected: isSelected,
                            onTap: () {
                              setState(() => selectedProjectId = null);
                              Navigator.pop(context);
                              _applyFilters();
                            },
                          );
                        }

                        final project = projects[index - 1];
                        return _buildSelectableTile(
                          title: project.name,
                          subtitle: project.key,
                          selected: selectedProjectId == project.id,
                          onTap: () {
                            setState(() => selectedProjectId = project.id);
                            Navigator.pop(context);
                            _applyFilters();
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _showMonthPicker() {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final t = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.45,
            minChildSize: 0.3,
            maxChildSize: 0.7,
            builder: (_, scrollController) {
              return Column(
                children: [
                  _buildBottomSheetHeader(t.home_select_month),

                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: months.length + 1, // + All
                      itemBuilder: (context, index) {
                        // ALL
                        if (index == 0) {
                          return _buildSelectableTile(
                            title: t.common_all,
                            subtitle: t.home_show_all_months,
                            selected: selectedMonth == 0,
                            onTap: () {
                              setState(() => selectedMonth = 0);
                              Navigator.pop(context);
                              _applyFilters();
                            },
                          );
                        }

                        final monthIndex = index;
                        return _buildSelectableTile(
                          title: months[monthIndex - 1],
                          selected: selectedMonth == monthIndex,
                          onTap: () {
                            setState(() => selectedMonth = monthIndex);
                            Navigator.pop(context);
                            _applyFilters();
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildProjectDistributionCard(List<RankingPieEntity> pieData) {
    if (pieData.isEmpty) {
      return const SizedBox.shrink();
    }

    final total = pieData.fold<int>(0, (sum, item) => sum + item.value);
    final t = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4169E1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.pie_chart,
                  color: Color(0xFF4169E1),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                t.home_project_distribution,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Center(
            child: SizedBox(
              width: 200,
              height: 200,
              child: Stack(
                children: [
                  CustomPaint(
                    painter: DonutChartPainter(pieData),
                    size: const Size(200, 200),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          t.common_total,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$total',
                          style: const TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4169E1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          ...pieData.map((item) {
            final percentage = total > 0
                ? (item.value / total * 100).toStringAsFixed(1)
                : '0.0';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _parseColor(item.color).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _parseColor(item.color),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    Text(
                      '$percentage%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _parseColor(item.color),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _parseColor(String colorString) {
    try {
      return Color(int.parse(colorString.replaceFirst('#', '0xFF')));
    } catch (e) {
      return const Color(0xFF4169E1);
    }
  }

  Widget _buildTaskDistributionCard(
    List<RankingCompletionChartEntity> completionChart,
  ) {
    final t = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.home_completion_status,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E3A5F),
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 250,
            child: CustomPaint(
              painter: BarChartPainter(completionChart),
              size: const Size(double.infinity, 250),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(Colors.green, t.home_done),
              const SizedBox(width: 24),
              _buildLegendItem(Colors.orange, t.home_pending_overdue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildPointsHistoryCard(
    List<RankingLogEntity> logs,
    RankingStatsEntity stats,
  ) {
    final totalPoints = logs.fold<int>(0, (sum, log) => sum + log.points);
    final t = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4169E1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.history,
                  color: Color(0xFF4169E1),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                t.home_points_history,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          if (logs.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(t.home_no_history),
              ),
            )
          else
            ...logs.map(
              (log) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildPointHistoryItem(
                  log.id,
                  log.title,
                  log.status,
                  log.points >= 0 ? '+${log.points}' : '${log.points}',
                  isNegative: log.points < 0,
                ),
              ),
            ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: totalPoints >= 0
                    ? [Colors.green.shade50, Colors.green.shade100]
                    : [Colors.red.shade50, Colors.red.shade100],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t.home_total_points,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  totalPoints >= 0 ? '+$totalPoints' : '$totalPoints',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: totalPoints >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointHistoryItem(
    String code,
    String description,
    String status,
    String points, {
    bool isNegative = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                code,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4169E1),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isNegative
                          ? const Color(0xFF4169E1)
                          : Colors.green,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      status,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    points,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isNegative ? Colors.red : Colors.green,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget buildSkeletonLoading() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI Header skeleton
          Container(
            height: 90,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          const SizedBox(height: 12),

          // Status cards grid (2 rows × 2 cards)
          Row(
            children: [
              Expanded(child: _skeletonCard()),
              const SizedBox(width: 12),
              Expanded(child: _skeletonCard()),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _skeletonCard()),
              const SizedBox(width: 12),
              Expanded(child: _skeletonCard()),
            ],
          ),

          const SizedBox(height: 12),

          // Filters card
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          const SizedBox(height: 12),

          // Project distribution (donut + legend)
          Container(
            height: 380,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          const SizedBox(height: 12),

          // Task completion bar chart
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          const SizedBox(height: 12),

          // Points history
          Container(
            height: 340,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _skeletonCard() {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

// Custom Bar Chart Painter cho Completion Status
// Custom Bar Chart Painter cho Completion Status
class BarChartPainter extends CustomPainter {
  final List<RankingCompletionChartEntity> data;

  BarChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final maxValue = data
        .fold<int>(0, (max, item) => math.max(max, item.done + item.notDone))
        .toDouble();

    final chartHeight = size.height - 60;
    final chartWidth = size.width - 60;
    final barWidth = chartWidth / (data.length * 2.8);
    final spacing = barWidth * 0.5;

    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    // Draw horizontal grid lines and Y-axis labels
    for (int i = 0; i <= 4; i++) {
      double y = size.height - 40 - (i * chartHeight / 4);
      canvas.drawLine(Offset(40, y), Offset(size.width - 10, y), gridPaint);

      textPainter.text = TextSpan(
        text: (maxValue * i / 4).toStringAsFixed(1),
        style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(5, y - 8));
    }

    // Tính toán số lượng labels hiển thị dựa vào số lượng data
    int labelInterval = 1;
    if (data.length > 12) {
      labelInterval = 2; // Hiển thị cách 1
    }
    if (data.length > 20) {
      labelInterval = 3; // Hiển thị cách 2
    }

    // Draw bars
    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      final x = 40 + (i * (barWidth + spacing) * 2);

      final doneHeight = maxValue > 0
          ? (item.done / maxValue) * chartHeight
          : 0.0;
      final notDoneHeight = maxValue > 0
          ? (item.notDone / maxValue) * chartHeight
          : 0.0;

      // Draw Done bar (Green) - Vuông góc không bo tròn
      if (item.done > 0) {
        final donePaint = Paint()
          ..color = Colors.green
          ..style = PaintingStyle.fill;

        final doneRect = Rect.fromLTWH(
          x,
          size.height - 40 - doneHeight,
          barWidth,
          doneHeight,
        );
        canvas.drawRect(doneRect, donePaint);

        // Draw value on top of bar
        if (doneHeight > 15) {
          textPainter.text = TextSpan(
            text: '${item.done}',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          );
          textPainter.layout();
          textPainter.paint(
            canvas,
            Offset(
              x + (barWidth - textPainter.width) / 2,
              size.height - 40 - doneHeight + 5,
            ),
          );
        }
      }

      // Draw Not Done bar (Orange) - Vuông góc không bo tròn
      if (item.notDone > 0) {
        final notDonePaint = Paint()
          ..color = Colors.orange
          ..style = PaintingStyle.fill;

        final notDoneRect = Rect.fromLTWH(
          x + barWidth + spacing * 0.5,
          size.height - 40 - notDoneHeight,
          barWidth,
          notDoneHeight,
        );
        canvas.drawRect(notDoneRect, notDonePaint);

        // Draw value on top of bar
        if (notDoneHeight > 15) {
          textPainter.text = TextSpan(
            text: '${item.notDone}',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          );
          textPainter.layout();
          textPainter.paint(
            canvas,
            Offset(
              x + barWidth + spacing * 0.5 + (barWidth - textPainter.width) / 2,
              size.height - 40 - notDoneHeight + 5,
            ),
          );
        }
      }

      // Draw X-axis label với interval để tránh chồng lấp
      if (i % labelInterval == 0 || i == data.length - 1) {
        textPainter.text = TextSpan(
          text: item.label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(x + barWidth - textPainter.width / 2, size.height - 25),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Custom Line Chart Painter với dữ liệu thực
class LineChartPainter extends CustomPainter {
  final List<RankingChartEntity> data;

  LineChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = const Color(0xFF4169E1)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = const Color(0xFF4169E1)
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    final maxValue = data.map((e) => e.count).reduce(math.max).toDouble();
    final chartWidth = size.width - 45;
    final chartHeight = size.height - 30;

    // Draw grid lines
    for (int i = 0; i <= 4; i++) {
      double y = size.height - 20 - (i * chartHeight / 4);
      canvas.drawLine(Offset(30, y), Offset(size.width - 10, y), gridPaint);

      textPainter.text = TextSpan(
        text: (maxValue * i / 4).toStringAsFixed(0),
        style: const TextStyle(fontSize: 9, color: Colors.grey),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(5, y - 6));
    }

    // Draw chart line
    final path = Path();
    for (int i = 0; i < data.length; i++) {
      double x = 35 + (i * chartWidth / (data.length - 1));
      double normalizedValue = maxValue > 0 ? data[i].count / maxValue : 0;
      double y = size.height - 20 - (normalizedValue * chartHeight);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

      canvas.drawCircle(Offset(x, y), 3, dotPaint);

      // Draw labels for first, middle, and last points
      if (i == 0 || i == data.length - 1 || i == data.length ~/ 2) {
        textPainter.text = TextSpan(
          text: data[i].label,
          style: const TextStyle(fontSize: 9, color: Colors.grey),
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(x - 10, size.height - 15));
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Custom Donut Chart Painter với dữ liệu thực
class DonutChartPainter extends CustomPainter {
  final List<RankingPieEntity> data;

  DonutChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 20;
    final total = data.fold<int>(0, (sum, item) => sum + item.value);

    double startAngle = -math.pi / 2;

    for (var item in data) {
      final sweepAngle = 2 * math.pi * (item.value / total);
      final paint = Paint()
        ..color = _parseColor(item.color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 40;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  Color _parseColor(String colorString) {
    try {
      return Color(int.parse(colorString.replaceFirst('#', '0xFF')));
    } catch (e) {
      return const Color(0xFF4169E1);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
