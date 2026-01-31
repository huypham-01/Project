import '../entities/lead_entity.dart';
import '../repositories/lead_repository.dart';

class GetLeadsUseCase {
  final LeadRepository repository;

  GetLeadsUseCase(this.repository);

  Future<List<LeadEntity>> call() {
    return repository.getLeads();
  }
}