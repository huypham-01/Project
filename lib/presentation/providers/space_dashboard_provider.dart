import 'package:flutter/material.dart';

import '../../domain/entities/space_dashboard_entity.dart';
import '../../domain/usecases/get_space_dashboard_usecase.dart';

class SpaceDashboardProvider extends ChangeNotifier {
  final GetSpaceDashboardUseCase useCase;

  SpaceDashboardProvider(this.useCase);

  SpaceDashboard? data;
  bool loading = false;

  Future<void> fetch(String spaceKey) async {
    loading = true;
    notifyListeners();

    data = await useCase(spaceKey);

    loading = false;
    notifyListeners();
  }
}
