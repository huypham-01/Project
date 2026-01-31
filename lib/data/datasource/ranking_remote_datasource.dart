import '../../core/constants/api_constants.dart';
import '../../services/network_service.dart';
import '../models/ranking_dashboard_model.dart';

abstract class RankingRemoteDatasource {
  Future<RankingDashboardModel> fetchDashboard({
    required String spaceId,
    required String month,
    required String year,
  });
}

class RankingRemoteDatasourceImpl implements RankingRemoteDatasource {
  final NetworkService networkService;

  RankingRemoteDatasourceImpl(this.networkService);

  @override
  Future<RankingDashboardModel> fetchDashboard({
    required String spaceId,
    required String month,
    required String year,
  }) async {
    final response = await networkService.get(
      ApiConstants.backend,
      queryParameters: {
        'c': 'Ranking',
        'm': 'dashboard',
        'space_id': spaceId,
        'month': month,
        'year': year,
      }..removeWhere((k, v) => v == null),
    );

    return RankingDashboardModel.fromJson(response.data);
  }
}
