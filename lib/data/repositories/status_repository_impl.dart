import 'package:todo/data/datasource/status_remote_datasource.dart';
import 'package:todo/domain/entities/status_entity.dart';
import 'package:todo/domain/repositories/status_repository.dart';

class StatusRepositoryImpl implements StatusRepository {
  final StatusRemoteDataSource remote;

  StatusRepositoryImpl(this.remote);

  @override
  Future<List<StatusEntity>> getStatuses() {
    return remote.getStatuses();
  }
}