import 'package:todo/domain/entities/type_entity.dart';
import 'package:todo/domain/repositories/type_repository.dart';

class GetTypesUseCase {
  final TypeRepository repository;

  GetTypesUseCase(this.repository);

  Future<List<TypeEntity>> call() {
    return repository.getTypes();
  }
}