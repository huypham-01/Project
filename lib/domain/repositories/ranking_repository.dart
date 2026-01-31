import '../entities/dashboard_entity.dart';

abstract class RankingRepository {
  Future<RankingDashboardEntity> getDashboard({
    required String spaceId,
    required String month,
    required String year,
  });
}