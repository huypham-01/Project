import '../entities/space_entity.dart';
import '../repositories/space_repository.dart';

class GetSpacesUseCase {
  final SpaceRepository repository;

  GetSpacesUseCase(this.repository);

  Future<List<SpaceEntity>> call({
    int page = 1,
    int perPage = 10,
    String query = '',
  }) {
    return repository.getSpaces(page: page, perPage: perPage, query: query);
  }
}

class CreateSpaceUseCase {
  final SpaceRepository repository;

  CreateSpaceUseCase(this.repository);

  Future<SpaceEntity> call({
    required String name,
    required String key,
    required String typeId,
    required String leadId,
    required String status,
  }) {
    return repository.createSpace(
      name: name,
      key: key,
      typeId: typeId,
      leadId: leadId,
      status: status,
    );
  }
}
class SetSpaceUsersUseCase {
  final SpaceRepository repository;

  SetSpaceUsersUseCase(this.repository);

  Future<void> call({
    required String spaceUuid,
    required List<String> userIds,
  }) {
    return repository.setSpaceUsers(
      spaceUuid: spaceUuid,
      userIds: userIds,
    );
  }
}
