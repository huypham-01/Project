import 'package:flutter/material.dart';

import '../../domain/entities/dashboard_entity.dart';
import '../../domain/usecases/get_ranking_dashboard_usecase.dart';

class RankingProvider extends ChangeNotifier {
  final GetRankingDashboardUseCase getDashboardUseCase;

  RankingProvider(this.getDashboardUseCase);

  RankingDashboardEntity? dashboard;
  bool loading = false;
  String? error;

  // current filters
  String spaceId = 'all';
  String month = 'all';
  String year = '2026';

  /// Load dashboard lần đầu
  Future<void> loadDashboard() async {
    await _fetchDashboard();
  }

  /// Apply filter từ UI
  Future<void> applyFilters({
    required String spaceId,
    required String month,
    required String year,
  }) async {
    this.spaceId = spaceId;
    this.month = month;
    this.year = year;

    await _fetchDashboard();
  }

  /// Private method fetch data
  Future<void> _fetchDashboard() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      dashboard = await getDashboardUseCase(
        spaceId: spaceId,
        month: month,
        year: year,
      );
    } catch (e) {
      error = e.toString();
    }

    loading = false;
    notifyListeners();
  }
}
