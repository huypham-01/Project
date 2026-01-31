class   HistoryEntity {
  final String uuid;
  final String content;
  final String createdDate;
  final String? createdByUsername;
  final HistoryDiffEntity diff;

  HistoryEntity({
    required this.uuid,
    required this.content,
    required this.createdDate,
    required this.diff,
    this.createdByUsername,
  });
}
class HistoryDiffEntity {
  final Map<String, dynamic> oldValues;
  final Map<String, dynamic> newValues;

  HistoryDiffEntity({
    required this.oldValues,
    required this.newValues,
  });
}