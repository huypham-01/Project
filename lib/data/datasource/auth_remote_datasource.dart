import '../../core/constants/api_constants.dart';
import '../../services/network_service.dart';

abstract class AuthRemoteDatasource {
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  });
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  });
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final NetworkService networkService;

  AuthRemoteDatasourceImpl(this.networkService);

  @override
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final res = await networkService.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Auth', 'm': 'login'},
      data: {'username': username, 'password': password},
    );
    return res.data;
  }

  @override
  Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final res = await networkService.post(
      ApiConstants.backend,
      queryParameters: {'c': 'Auth', 'm': 'changePassword'},
      data: {
        'confirmPassword': confirmPassword,
        'newPassword': newPassword,
        'oldPassword': oldPassword,
      },
    );
    return res.data;
  }
}
