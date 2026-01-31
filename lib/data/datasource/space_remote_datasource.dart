import '../../services/network_service.dart';
import '../models/space_model.dart';
import '../../core/constants/api_constants.dart';

abstract class SpaceRemoteDataSource {
  Future<List<SpaceModel>> getSpaces({int page, int perPage, String query});
  Future<SpaceModel> createSpace(Map<String, dynamic> payload);
  Future<void> setUsers(String uuid, List<String> userIds);
}

class SpaceRemoteDataSourceImpl implements SpaceRemoteDataSource {
  final NetworkService networkService;

  SpaceRemoteDataSourceImpl(this.networkService);

  @override
  Future<List<SpaceModel>> getSpaces({
    int page = 1,
    int perPage = 10,
    String query = '',
  }) async {
    final response = await networkService.get(
      ApiConstants.backend,
      queryParameters: {
        'c': 'Space',
        'm': 'index',
        'q': query.isNotEmpty ? query : null,
        'sort_by': 'created_date',
        'sort_dir': 'desc',
        'page': page,
        'per_page': perPage,
      }..removeWhere((k, v) => v == null),
    );

    final List data = response.data['data'];
    return data.map((e) => SpaceModel.fromJson(e)).toList();
  }

  /// ===== POST: CREATE SPACE =====
  @override
  Future<SpaceModel> createSpace(Map<String, dynamic> payload) async {
    final response = await networkService.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Space', 'm': 'store'},
      data: payload,
    );

    return SpaceModel.fromJson(response.data['data']);
  }

  /// ===== POST: SET USERS =====
  @override
  Future<void> setUsers(String uuid, List<String> userIds) async {
    await networkService.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Space', 'm': 'setUsers', 'uuid': uuid},
      data: {'user_ids': userIds},
    );
  }
}
