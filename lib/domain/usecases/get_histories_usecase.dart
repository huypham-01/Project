import '../entities/history_entity.dart';
import '../repositories/history_repository.dart';

class GetHistoriesUseCase {
  final HistoryRepository repository;

  GetHistoriesUseCase(this.repository);

  Future<List<HistoryEntity>> call({required String taskId}) {
    return repository.getHistories(taskId);
  }
}