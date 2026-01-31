class TaskAllEntity {
  final String uuid;
  final String title;
  final String status;
  final String key;
  final String? startDate;
  final String? dueDate;
  final String spaceKey;
  final String spaceUuid;
  final String? parentId;
  final String? reporter;

  late List<TaskAllEntity> children;

  TaskAllEntity({
    required this.uuid,
    required this.title,
    required this.key,
    this.startDate,
    this.dueDate,
    required this.spaceKey,
    required this.spaceUuid,
    required this.status,
    this.parentId,
    this.reporter,
    this.children = const [],
  });

}
