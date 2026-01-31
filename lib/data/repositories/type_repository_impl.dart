import 'package:todo/data/datasource/type_remote_datasource.dart';
import 'package:todo/domain/entities/type_entity.dart';
import 'package:todo/domain/repositories/type_repository.dart';

class TypeRepositoryImpl implements TypeRepository {
  final TypeRemoteDataSource remote;

  TypeRepositoryImpl(this.remote);

  @override
  Future<List<TypeEntity>> getTypes() {
    return remote.getTypes();
  }
}