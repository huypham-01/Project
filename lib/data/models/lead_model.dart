import '../../domain/entities/lead_entity.dart';

class LeadModel extends LeadEntity {
  LeadModel({
    required super.value,
    required super.label,
    required super.username,
    required super.email,
    super.departmentId,
    super.departmentName,
  });

  factory LeadModel.fromJson(Map<String, dynamic> json) {
    return LeadModel(
      value: json['value'],
      label: json['label'],
      username: json['username'],
      email: json['email'],
      departmentId: json['department_id'],
      departmentName: json['department_name'],
    );
  }
}
