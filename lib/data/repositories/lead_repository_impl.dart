import 'package:todo/data/datasource/lead_remote_datasource.dart';

import '../../domain/entities/lead_entity.dart';
import '../../domain/repositories/lead_repository.dart';

class LeadRepositoryImpl implements LeadRepository {
  final LeadRemoteDataSource remote;

  LeadRepositoryImpl(this.remote);

  @override
  Future<List<LeadEntity>> getLeads() {
    return remote.getLeads();
  }
}