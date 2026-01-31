class SubtaskModel {
  final String uuid;
  final String key;
  final String title;
  final String status;
  final String? assigneeUsername;

  SubtaskModel.fromJson(Map<String, dynamic> json)
    : uuid = json['uuid'],
      key = json['key'],
      title = json['title'],
      status = json['status'],
      assigneeUsername = json['assignee_username'];
}
