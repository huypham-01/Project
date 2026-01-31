class HistoryModel {
  final String uuid;
  final String content;
  final Map<String, dynamic> diff;
  final String createdDate;
  final String? createdByUsername;

  HistoryModel({
    required this.uuid,
    required this.content,
    required this.diff,
    required this.createdDate,
    this.createdByUsername,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      uuid: json['uuid'],
      content: json['content'],
      diff: Map<String, dynamic>.from(json['diff'] ?? {}),
      createdDate: json['created_date'],
      createdByUsername: json['created_by_username'],
    );
  }
}
