import '../../domain/entities/dashboard_entity.dart';

class RankingDashboardModel extends RankingDashboardEntity {
  RankingDashboardModel({
    required super.projects,
    required super.stats,
    required super.trendChart,
    required super.completionChart,
    required super.pieData,
    required super.logs,
  });

  factory RankingDashboardModel.fromJson(Map<String, dynamic> json) {
    return RankingDashboardModel(
      projects: (json['projects'] as List)
          .map((e) => RankingProjectModel.fromJson(e))
          .toList(),
      stats: RankingStatsModel.fromJson(json['stats']),
      trendChart: (json['trend_chart'] as List)
          .map((e) => RankingChartModel.fromJson(e))
          .toList(),
      completionChart: (json['completion_chart'] as List)
          .map((e) => RankingCompletionChartModel.fromJson(e))
          .toList(),
      pieData: (json['pie_data'] as List)
          .map((e) => RankingPieModel.fromJson(e))
          .toList(),
      logs: (json['logs'] as List)
          .map((e) => RankingLogModel.fromJson(e))
          .toList(),
    );
  }
}
class RankingProjectModel extends RankingProjectEntity {
  RankingProjectModel({
    required super.id,
    required super.name,
    required super.key,
  });

  factory RankingProjectModel.fromJson(Map<String, dynamic> json) {
    return RankingProjectModel(
      id: json['id'],
      name: json['name'],
      key: json['key'],
    );
  }
}
class RankingStatsModel extends RankingStatsEntity {
  RankingStatsModel({
    required super.done,
    required super.overdue,
    required super.notStarted,
    required super.total,
    required super.currentPoints,
  });

  factory RankingStatsModel.fromJson(Map<String, dynamic> json) {
    return RankingStatsModel(
      done: json['done'],
      overdue: json['overdue'],
      notStarted: json['not_started'],
      total: json['total'],
      currentPoints: json['current_points'],
    );
  }
}
class RankingChartModel extends RankingChartEntity {
  RankingChartModel({
    required super.label,
    required super.count,
  });

  factory RankingChartModel.fromJson(Map<String, dynamic> json) {
    return RankingChartModel(
      label: json['label'],
      count: json['count'],
    );
  }
}
class RankingCompletionChartModel extends RankingCompletionChartEntity {
  RankingCompletionChartModel({
    required super.label,
    required super.done,
    required super.notDone,
  });

  factory RankingCompletionChartModel.fromJson(Map<String, dynamic> json) {
    return RankingCompletionChartModel(
      label: json['label'],
      done: json['done'],
      notDone: json['not_done'],
    );
  }
}
class RankingPieModel extends RankingPieEntity {
  RankingPieModel({
    required super.name,
    required super.value,
    required super.color,
  });

  factory RankingPieModel.fromJson(Map<String, dynamic> json) {
    return RankingPieModel(
      name: json['name'],
      value: int.tryParse(json['value'].toString()) ?? 0,
      color: json['color'],
    );
  }
}
class RankingLogModel extends RankingLogEntity {
  RankingLogModel({
    required super.id,
    required super.title,
    required super.status,
    required super.points,
    required super.type,
  });

  factory RankingLogModel.fromJson(Map<String, dynamic> json) {
    return RankingLogModel(
      id: json['id'],
      title: json['title'],
      status: json['status'],
      points: json['points'],
      type: json['type'],
    );
  }
}
