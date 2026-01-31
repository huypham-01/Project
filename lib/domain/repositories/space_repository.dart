import '../entities/space_entity.dart';

abstract class SpaceRepository {
  Future<List<SpaceEntity>> getSpaces({int page, int perPage, String query});
  Future<SpaceEntity> createSpace({
    required String name,
    required String key,
    required String typeId,
    required String leadId,
    required String status,
  });
  Future<void> setSpaceUsers({
    required String spaceUuid,
    required List<String> userIds,
  });
}
