import 'package:todo/core/constants/api_constants.dart';
import 'package:todo/data/models/type_model.dart';
import 'package:todo/services/network_service.dart';

abstract class TypeRemoteDataSource {
  Future<List<TypeModel>> getTypes();
}

class TypeRemoteDataSourceImpl implements TypeRemoteDataSource {
  final NetworkService networkService;

  TypeRemoteDataSourceImpl(this.networkService);

  @override
  Future<List<TypeModel>> getTypes() async {
    // final response = await network.get('/types');
    // // /types trả JSON bạn gửi

    // final List list = response.data['data'];
    // return list.map((e) => TypeModel.fromJson(e)).toList();
    final response = await networkService.get(
      ApiConstants.backend,
      queryParameters: {'c': 'Space', 'm': 'types'}
        ..removeWhere((k, v) => v == null),
    );

    final List data = response.data['data'];
    return data.map((e) => TypeModel.fromJson(e)).toList();
  }
}
