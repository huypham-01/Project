import '../entities/auth_token_entity.dart';
import '../repositories/auth_repository.dart';

class AuthUser {
  final AuthRepository repository;

  AuthUser(this.repository);

  Future<AuthTokenEntity> call(String username, String password) {
    return repository.login(username, password);
  }

  Future<void> changePass({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    return repository.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
  }
}
