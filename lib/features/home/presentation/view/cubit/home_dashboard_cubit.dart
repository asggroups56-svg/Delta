import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/home_dashboard_metrics.dart';
import '../../../data/models/income_and_expenses_chart_model.dart';
import '../../../data/models/sales_and_returns_chart_model.dart';
import '../../../data/repository/home_repo.dart';
import 'home_dashboard_state.dart';

/// Loads and aggregates the two home endpoints once so the hero, KPI cards,
/// insights and charts all share a single, consistent snapshot.
class HomeDashboardCubit extends Cubit<HomeDashboardState> {
  final HomeRepo _repo;

  HomeDashboardCubit(this._repo) : super(const HomeDashboardState());

  Future<void> load({bool forceRefresh = false}) async {
    if (isClosed) return;

    final refreshCount = forceRefresh
        ? state.refreshCount + 1
        : state.refreshCount;

    emit(
      HomeDashboardState(
        metrics: state.metrics,
        isLoading: state.metrics == null,
        isRefreshing: state.metrics != null,
        refreshCount: refreshCount,
      ),
    );

    SalesAndReturnsChartModel? sales;
    IncomeAndExpensesChartModel? flow;
    Object? lastError;

    await Future.wait([
      _repo.getSalesAndReturnsChart(forceRefresh: forceRefresh).then((value) {
        sales = value;
      }).catchError((Object error) {
        lastError = error;
        debugPrint('HomeDashboardCubit sales error: $error');
      }),
      _repo.getIncomeAndExpensesChart(forceRefresh: forceRefresh).then((value) {
        flow = value;
      }).catchError((Object error) {
        lastError = error;
        debugPrint('HomeDashboardCubit flow error: $error');
      }),
    ]);

    if (isClosed) return;

    if (sales == null && flow == null) {
      emit(
        HomeDashboardState(
          metrics: state.metrics,
          errorMessage: lastError?.toString() ?? 'Unable to load dashboard data.',
          refreshCount: refreshCount,
        ),
      );
      return;
    }

    emit(
      HomeDashboardState(
        metrics: HomeDashboardMetrics(
          salesMonths: sales?.months ?? state.metrics?.salesMonths ?? const [],
          flowMonths: flow?.months ?? state.metrics?.flowMonths ?? const [],
        ),
        refreshCount: refreshCount,
      ),
    );
  }
}
