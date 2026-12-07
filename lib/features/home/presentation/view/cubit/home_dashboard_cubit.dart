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

    try {
      final responses = await Future.wait<Object>([
        _repo.getSalesAndReturnsChart(forceRefresh: forceRefresh),
        _repo.getIncomeAndExpensesChart(forceRefresh: forceRefresh),
      ]);
      if (isClosed) return;

      final sales = responses[0] as SalesAndReturnsChartModel;
      final flow = responses[1] as IncomeAndExpensesChartModel;

      emit(
        HomeDashboardState(
          metrics: HomeDashboardMetrics(
            salesMonths: sales.months,
            flowMonths: flow.months,
          ),
          refreshCount: refreshCount,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        HomeDashboardState(
          metrics: state.metrics,
          errorMessage: 'Unable to load dashboard data.',
          refreshCount: refreshCount,
        ),
      );
    }
  }
}
