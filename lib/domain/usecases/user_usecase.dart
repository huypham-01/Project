import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

class UsersUseCase {
  final UserRepository repository;

  UsersUseCase(this.repository);

  Future<List<UserEntity>> call(String spaceUuid) {
    return repository.getUsers(spaceUuid);
  }
}