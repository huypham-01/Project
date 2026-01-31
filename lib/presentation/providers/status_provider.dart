import 'package:flutter/material.dart';
import 'package:todo/domain/entities/status_entity.dart';
import 'package:todo/domain/usecases/get_statuses_usecase.dart';

class StatusProvider extends ChangeNotifier {
  final GetStatusesUseCase getStatusesUseCase;

  StatusProvider(this.getStatusesUseCase);

  List<StatusEntity> statuses = [];
  bool isLoading = false;

  Future<void> loadStatuses() async {
    isLoading = true;
    notifyListeners();

    try {
      statuses = await getStatusesUseCase();
    } catch (e) {
      debugPrint(e.toString());
    }

    isLoading = false;
    notifyListeners();
  }
}