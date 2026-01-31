import 'package:todo/domain/entities/status_entity.dart';

class StatusModel extends StatusEntity {
  StatusModel({required super.value, required super.label});

  factory StatusModel.fromJson(Map<String, dynamic> json) {
    return StatusModel(value: json['value'], label: json['label']);
  }
}
