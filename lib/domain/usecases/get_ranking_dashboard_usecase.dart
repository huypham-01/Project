
import '../entities/dashboard_entity.dart';
import '../repositories/ranking_repository.dart';

class GetRankingDashboardUseCase {
  final RankingRepository repository;

  GetRankingDashboardUseCase(this.repository);

  Future<RankingDashboardEntity> call({
    required String spaceId,
    required String month,
    required String year,
  }) {
    return repository.getDashboard(
      spaceId: spaceId,
      month: month,
      year: year,
    );
  }
}
