class LeadEntity {
  final String value;
  final String label;
  final String username;
  final String email;
  final String? departmentId;
  final String? departmentName;

  LeadEntity({
    required this.value,
    required this.label,
    required this.username,
    required this.email,
    this.departmentId,
    this.departmentName,
  });
}