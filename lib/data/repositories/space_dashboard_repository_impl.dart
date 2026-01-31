import '../../domain/entities/space_dashboard_entity.dart';
import '../../domain/repositories/space_dashboard_repository.dart';
import '../datasource/spacedetails/summary_remote_datasource.dart';
import '../models/space_dashboard_model.dart';

class SpaceDashboardRepositoryImpl implements SpaceDashboardRepository {
  final SpaceDashboardRemoteDatasource remote;

  SpaceDashboardRepositoryImpl(this.remote);

  @override
  Future<SpaceDashboard> getStats(String spaceKey) async {
    final res = await remote.getStats(spaceKey);
    final model = SpaceDashboardModel.fromJson(res);

    return SpaceDashboard(
      totalTasks: model.summary.totalTasks,
      completedTasks: model.summary.completedTasks,
      updatedTasks: model.summary.updatedTasks,
      createdTasks: model.summary.createdTasks,
      overdue: model.summary.overdue,
      chart: model.statusChart
          .map((e) => Status(name: e.name, count: e.count))
          .toList(),
      activities: model.activities
          .map(
            (e) => Activity(
              content: e.content,
              createdBy: e.createdBy,
              taskKey: e.taskKey,
              createdDate: e.createdDate,
            ),
          )
          .toList(),
      urgentTasks: model.urgentTasks
          .map(
            (e) => UrgentTask(
              title: e.title,
              priority: e.priority,
              assignee: e.assignee,
            ),
          )
          .toList(),
    );
  }
}
