import '../entities/space_dashboard_entity.dart';
import '../repositories/space_dashboard_repository.dart';

class GetSpaceDashboardUseCase {
  final SpaceDashboardRepository repository;

  GetSpaceDashboardUseCase(this.repository);

  Future<SpaceDashboard> call(String spaceKey) {
    return repository.getStats(spaceKey);
  }
}