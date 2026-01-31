import '../entities/space_dashboard_entity.dart';

abstract class SpaceDashboardRepository {
  Future<SpaceDashboard> getStats(String spaceKey);
}
