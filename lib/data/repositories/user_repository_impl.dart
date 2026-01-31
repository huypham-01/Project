import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasource/user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDatasource remote;

  UserRepositoryImpl(this.remote);

  @override
  Future<List<UserEntity>> getUsers(String spaceUuid) async {
    final res = await remote.getUsers(spaceUuid: spaceUuid);

    return res
        .map((e) => UserModel.fromJson(e))
        .map(
          (m) => UserEntity(
            uuid: m.uuid,
            username: m.username,
            email: m.email,
          ),
        )
        .toList();
  }
}