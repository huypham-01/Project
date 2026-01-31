import '../../domain/entities/dashboard_entity.dart';
import '../../domain/repositories/ranking_repository.dart';
import '../datasource/ranking_remote_datasource.dart';

class RankingRepositoryImpl implements RankingRepository {
  final RankingRemoteDatasource remote;

  RankingRepositoryImpl(this.remote);

  @override
  Future<RankingDashboardEntity> getDashboard({
    required String spaceId,
    required String month,
    required String year,
  }) async {
    final model = await remote.fetchDashboard(
      spaceId: spaceId,
      month: month,
      year: year,
    );

    return model; 
  }
}
