import 'package:todo/core/constants/api_constants.dart';
import 'package:todo/data/models/status_model.dart';
import 'package:todo/services/network_service.dart';

abstract class StatusRemoteDataSource {
  Future<List<StatusModel>> getStatuses();
}

class StatusRemoteDataSourceImpl implements StatusRemoteDataSource {
  final NetworkService networkService;

  StatusRemoteDataSourceImpl(this.networkService);

  @override
  Future<List<StatusModel>> getStatuses() async {
    final response = await networkService.get(
      ApiConstants.backend,
      queryParameters: {'c': 'Space', 'm': 'statuses'}
        ..removeWhere((k, v) => v == null),
    );

    final List data = response.data['data'];
    return data.map((e) => StatusModel.fromJson(e)).toList();
  }
}
