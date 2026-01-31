import 'package:todo/domain/entities/lead_entity.dart';

abstract class LeadRepository {
  Future<List<LeadEntity>> getLeads();
}