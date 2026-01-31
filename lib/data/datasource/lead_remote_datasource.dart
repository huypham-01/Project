import 'package:todo/core/constants/api_constants.dart';
import 'package:todo/data/models/lead_model.dart';
import 'package:todo/services/network_service.dart';

abstract class LeadRemoteDataSource {
  Future<List<LeadModel>> getLeads();
}

class LeadRemoteDataSourceImpl implements LeadRemoteDataSource {
  final NetworkService networkService;

  LeadRemoteDataSourceImpl(this.networkService);

  @override
  Future<List<LeadModel>> getLeads() async {
    final response = await networkService.get(
      ApiConstants.backend,
      queryParameters: {'c': 'Space', 'm': 'leads'}
        ..removeWhere((k, v) => v == null),
    );

    final List list = response.data['data'];
    return list.map((e) => LeadModel.fromJson(e)).toList();
  }
}
