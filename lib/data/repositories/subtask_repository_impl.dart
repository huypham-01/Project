import 'package:todo/domain/entities/subtask_entity.dart';

import '../../domain/repositories/subtask_repository.dart';
import '../datasource/subtask_remote_datasource.dart';
import '../models/subtask_model.dart';

class SubtaskRepositoryImpl implements SubtaskRepository {
  final SubtaskRemoteDatasource remote;

  SubtaskRepositoryImpl(this.remote);

  @override
  Future<List<SubTaskEntity>> getSubTasks(String taskId) async {
    final res = await remote.getSubTasks(taskId: taskId);

    return res
        .map((e) => SubtaskModel.fromJson(e))
        .map(
          (m) => SubTaskEntity(
            uuid: m.uuid,
            key: m.key,
            title: m.title,
            status: m.status,
            assigneeUsername: m.assigneeUsername,
            isTem: false
          ),
        )
        .toList();
  }
}
