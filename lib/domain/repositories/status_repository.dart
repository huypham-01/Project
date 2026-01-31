import 'package:todo/domain/entities/status_entity.dart';

abstract class StatusRepository {
  Future<List<StatusEntity>> getStatuses();
}