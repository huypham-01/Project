
import 'package:todo/domain/entities/type_entity.dart';

abstract class TypeRepository {
  Future<List<TypeEntity>> getTypes();
}