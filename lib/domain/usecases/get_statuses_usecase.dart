import 'package:todo/domain/entities/status_entity.dart';
import 'package:todo/domain/repositories/status_repository.dart';

class GetStatusesUseCase {
  final StatusRepository repository;

  GetStatusesUseCase(this.repository);

  Future<List<StatusEntity>> call() {
    return repository.getStatuses();
  }
}