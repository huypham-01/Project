import '../../domain/entities/history_entity.dart';
import '../../domain/repositories/history_repository.dart';
import '../datasource/history_remote_datasource.dart';
import '../models/history_model.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final HistoryRemoteDatasource remote;

  HistoryRepositoryImpl(this.remote);

  @override
  Future<List<HistoryEntity>> getHistories(String taskId) async {
    final res = await remote.getHistories(taskId: taskId);

    return res.map((e) {
      final model = HistoryModel.fromJson(e);

      return HistoryEntity(
        uuid: model.uuid,
        content: model.content,
        createdDate: model.createdDate,
        createdByUsername: model.createdByUsername,
        diff: HistoryDiffEntity(
          oldValues: Map<String, dynamic>.from(model.diff['old'] ?? {}),
          newValues: Map<String, dynamic>.from(model.diff['new'] ?? {}),
        ),
      );
    }).toList();
  }
}
