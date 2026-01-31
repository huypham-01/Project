import 'package:todo/data/datasource/space_remote_datasource.dart';

import '../../core/errors/network_exception.dart';
import '../../domain/entities/space_entity.dart';
import '../../domain/repositories/space_repository.dart';

class SpaceRepositoryImpl implements SpaceRepository {
  final SpaceRemoteDataSource remoteDataSource;

  SpaceRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<SpaceEntity>> getSpaces({
    int page = 1,
    int perPage = 10,
    String query = '',
  }) {
    return remoteDataSource.getSpaces(
      page: page,
      perPage: perPage,
      query: query,
    );
  }

  @override
  Future<SpaceEntity> createSpace({
    required String name,
    required String key,
    required String typeId,
    required String leadId,
    required String status,
  }) {
    try {
      return remoteDataSource.createSpace({
        "name": name,
        "key": key,
        "type_id": typeId,
        "lead_id": leadId,
        "status": status,
      });
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Create space failed');
    }
  }

  @override
  Future<void> setSpaceUsers({
    required String spaceUuid,
    required List<String> userIds,
  }) {
    // return remoteDataSource.setUsers(spaceUuid, userIds);
    try {
      return remoteDataSource.setUsers(spaceUuid, userIds);
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw NetworkException(message: 'Set space users failed');
    }
  }
}
