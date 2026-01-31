import '../../core/constants/api_constants.dart';
import '../../services/network_service.dart';

abstract class UserRemoteDatasource {
  Future<List<dynamic>> getUsers({required String spaceUuid});
}

class UserRemoteDatasourceImpl implements UserRemoteDatasource {
  final NetworkService network;

  UserRemoteDatasourceImpl(this.network);

  @override
  Future<List<dynamic>> getUsers({required String spaceUuid}) async {
    final res = await network.get(
      ApiConstants.backend,
      queryParameters: {'c': 'Space', 'm': 'users', 'uuid': spaceUuid},
    );

    return res.data['data'];
  }
}
