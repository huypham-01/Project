import 'package:todo/data/datasource/remote/api_client.dart';
import 'package:todo/data/models/user_model.dart';
import 'package:todo/services/secure_storage_service.dart';

import '../../../domain/entities/user.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../domain/entities/auth_token_entity.dart';
import '../datasource/auth_remote_datasource.dart';
import '../models/auth_token_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remote;

  AuthRepositoryImpl(this.remote);

  @override
  Future<AuthTokenEntity> login(
    String username,
    String password,
  ) async {
    final data = await remote.login(
      username: username,
      password: password,
    );

    final model = AuthTokenModel.fromJson(data);

    return AuthTokenEntity(
      accessToken: model.accessToken,
      expiresIn: model.expiresIn,
    );
  }
  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    return remote.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
  }
}
