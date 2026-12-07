import 'income_and_expenses_chart_model.dart';
import 'sales_and_returns_chart_model.dart';

/// Aggregated, presentation-ready metrics derived from the two dashboard
/// endpoints (`SalesAndReturnsChart` and `IncomeAndExpensesChart`).
///
/// Keeping the calculations here means every widget on the home screen reads
/// the same numbers, so the hero, KPI cards and insights can never disagree.
class HomeDashboardMetrics {
  final List<MonthlySalesAndReturns> salesMonths;
  final List<MonthlyIncomeAndExpenses> flowMonths;

  const HomeDashboardMetrics({
    required this.salesMonths,
    required this.flowMonths,
  });

  // ── Sales ────────────────────────────────────────────────────────────────

  double get totalGrossSales => _sum(salesMonths.map((month) => month.sales));

  double get totalSalesReturns =>
      _sum(salesMonths.map((month) => month.salesReturns));

  double get totalNetSales => _sum(salesMonths.map((month) => month.netSales));

  int get activeSalesMonths => salesMonths
      .where(
        (month) =>
            month.sales != 0 || month.salesReturns != 0 || month.netSales != 0,
      )
      .length;

  double get averageMonthlyNetSales =>
      activeSalesMonths == 0 ? 0 : totalNetSales / activeSalesMonths;

  double get returnRate =>
      totalGrossSales <= 0 ? 0 : (totalSalesReturns / totalGrossSales) * 100;

  MonthlySalesAndReturns? get bestSalesMonth {
    if (salesMonths.isEmpty) return null;
    return salesMonths.reduce(
      (best, month) => month.netSales > best.netSales ? month : best,
    );
  }

  List<double> get netSalesSeries =>
      salesMonths.map((month) => month.netSales).toList(growable: false);

  // ── Revenue & expenses ───────────────────────────────────────────────────

  double get totalIncome => _sum(flowMonths.map((month) => month.income));

  double get totalExpenses => _sum(flowMonths.map((month) => month.expenses));

  double get netCashFlow => totalIncome - totalExpenses;

  int get activeFlowMonths => flowMonths
      .where((month) => month.income != 0 || month.expenses != 0)
      .length;

  double get netMargin =>
      totalIncome <= 0 ? 0 : (netCashFlow / totalIncome) * 100;

  double get expenseRatio =>
      totalIncome <= 0 ? 0 : (totalExpenses / totalIncome) * 100;

  List<double> get netCashFlowSeries => flowMonths
      .map((month) => month.income - month.expenses)
      .toList(growable: false);

  // ── Month-over-month deltas (based on the latest active month) ───────────

  double? get netSalesMoM => _percentChange(netSalesSeries);

  double? get salesReturnsMoM => _percentChange(
    salesMonths.map((month) => month.salesReturns).toList(growable: false),
  );

  double? get incomeMoM =>
      _percentChange(flowMonths.map((month) => month.income).toList());

  double? get expensesMoM =>
      _percentChange(flowMonths.map((month) => month.expenses).toList());

  double? get netCashFlowMoM => _percentChange(netCashFlowSeries);

  /// Change in net margin, expressed in percentage points.
  double? get netMarginMoM {
    final index = _lastNonZeroIndex(netCashFlowSeries);
    if (index == null || index <= 0) return null;

    final previous = flowMonths[index - 1];
    if (previous.income <= 0) return null;

    final previousMargin =
        (previous.income - previous.expenses) / previous.income * 100;
    return netMargin - previousMargin;
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  static double _sum(Iterable<double> values) =>
      values.fold(0, (total, value) => total + value);

  static int? _lastNonZeroIndex(List<double> values) {
    for (var index = values.length - 1; index >= 0; index--) {
      if (values[index] != 0) return index;
    }
    return null;
  }

  static double? _percentChange(List<double> values) {
    final index = _lastNonZeroIndex(values);
    if (index == null || index <= 0) return null;

    final previous = values[index - 1];
    if (previous == 0) return null;

    return ((values[index] - previous) / previous.abs()) * 100;
  }
}
