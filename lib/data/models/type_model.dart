import 'package:todo/domain/entities/type_entity.dart';

class TypeModel extends TypeEntity {
  TypeModel({
    required super.value,
    required super.label,
  });

  factory TypeModel.fromJson(Map<String, dynamic> json) {
    return TypeModel(
      value: json['value'],
      label: json['label'],
    );
  }
}