class RankingDashboardEntity {
  final List<RankingProjectEntity> projects;
  final RankingStatsEntity stats;
  final List<RankingChartEntity> trendChart;
  final List<RankingCompletionChartEntity> completionChart;
  final List<RankingPieEntity> pieData;
  final List<RankingLogEntity> logs;

  RankingDashboardEntity({
    required this.projects,
    required this.stats,
    required this.trendChart,
    required this.completionChart,
    required this.pieData,
    required this.logs,
  });
}
class RankingProjectEntity {
  final String id;
  final String name;
  final String key;

  RankingProjectEntity({
    required this.id,
    required this.name,
    required this.key,
  });
}


class RankingStatsEntity {
  final int done;
  final int overdue;
  final int notStarted;
  final int total;
  final int currentPoints;

  RankingStatsEntity({
    required this.done,
    required this.overdue,
    required this.notStarted,
    required this.total,
    required this.currentPoints,
  });
}
class RankingChartEntity {
  final String label;
  final int count;

  RankingChartEntity({
    required this.label,
    required this.count,
  });
}
class RankingCompletionChartEntity {
  final String label;
  final int done;
  final int notDone;

  RankingCompletionChartEntity({
    required this.label,
    required this.done,
    required this.notDone,
  });
}
class RankingPieEntity {
  final String name;
  final int value;
  final String color;

  RankingPieEntity({
    required this.name,
    required this.value,
    required this.color,
  });
}
class RankingLogEntity {
  final String id;
  final String title;
  final String status;
  final int points;
  final String type;

  RankingLogEntity({
    required this.id,
    required this.title,
    required this.status,
    required this.points,
    required this.type,
  });
}
