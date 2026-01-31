import '../../domain/entities/space_entity.dart';

class SpaceModel extends SpaceEntity {
  SpaceModel({
    required super.uuid,
    required super.name,
    required super.key,
    required super.typeId,
     required super.leadId,
    required super.status,
  });

  factory SpaceModel.fromJson(Map<String, dynamic> json) {
    return SpaceModel(
      uuid: json['uuid'],
      name: json['name'],
      key: json['key'],
      typeId: json['type_id'],
      leadId: json['lead_id'],
      status: json['status'],
    );
  }
}
class ProjectUIModel {
  final String id;
  final String title;
  final String key;
  bool isStarred;

  ProjectUIModel({
    required this.id,
    required this.title,
    required this.key,
    this.isStarred = false,
  });
}
