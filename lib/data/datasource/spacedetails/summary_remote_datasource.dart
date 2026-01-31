import '../../../core/constants/api_constants.dart';
import '../../../services/network_service.dart';

abstract class SpaceDashboardRemoteDatasource {
  Future<Map<String, dynamic>> getStats(String spaceKey);
}

class SpaceDashboardRemoteDatasourceImpl
    implements SpaceDashboardRemoteDatasource {
  final NetworkService networkService;

  SpaceDashboardRemoteDatasourceImpl(this.networkService);

  @override
  Future<Map<String, dynamic>> getStats(String spaceKey) async {
    final response = await networkService.get(
      ApiConstants.backend,
      queryParameters: {
        'c': 'SpaceDashboard',
        'm': 'stats',
        'space_key': spaceKey,
      },
    );

    return response.data as Map<String, dynamic>;
  }
}
