import 'package:dio/dio.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/network/api_consumer.dart';
import 'package:my_template/core/network/end_points.dart';
import '../models/income_and_expenses_chart_model.dart';
import '../models/sales_and_returns_chart_model.dart';
class HomeRepo {
  final ApiConsumer _apiConsumer;
  HomeRepo(this._apiConsumer);
  // The home screen feeds several widgets (hero, KPIs, charts) from the same
  // two endpoints. Sharing the in-flight request keeps that to one call per
  // endpoint per refresh instead of one per widget.
  Future<IncomeAndExpensesChartModel>? _incomeExpensesCache;
  Future<SalesAndReturnsChartModel>? _salesReturnsCache;
  Future<IncomeAndExpensesChartModel> getIncomeAndExpensesChart({
    bool forceRefresh = false,
  }) {
    if (forceRefresh) _incomeExpensesCache = null;
    final cached = _incomeExpensesCache;
    if (cached != null) return cached;
    late final Future<IncomeAndExpensesChartModel> future;
    future = () async {
      try {
        return await _fetchIncomeAndExpensesChart();
      } catch (_) {
        if (identical(_incomeExpensesCache, future)) {
          _incomeExpensesCache = null;
        }
        rethrow;
      }
    }();
    _incomeExpensesCache = future;
    return future;
  }

  Future<SalesAndReturnsChartModel> getSalesAndReturnsChart({
    bool forceRefresh = false,
  }) {
    if (forceRefresh) _salesReturnsCache = null;

    final cached = _salesReturnsCache;
    if (cached != null) return cached;

    late final Future<SalesAndReturnsChartModel> future;
    future = () async {
      try {
        return await _fetchSalesAndReturnsChart();
      } catch (_) {
        if (identical(_salesReturnsCache, future)) {
          _salesReturnsCache = null;
        }
        rethrow;
      }
    }();
    _salesReturnsCache = future;
    return future;
  }

  /// Drops both cached responses so the next read hits the network.
  void clearChartCache() {
    _incomeExpensesCache = null;
    _salesReturnsCache = null;
  }

  Future<IncomeAndExpensesChartModel> _fetchIncomeAndExpensesChart() async {
    final response = await _apiConsumer.post(
      EndPoints.incomeAndExpensesChart,
      body: {'AccountNo': null, 'AccountType': null, 'FinalAccount': null},
      options: Options(headers: _authHeaders()),
    );
    if (response is! Map || response.keys.any((key) => key is! String)) {
      throw const FormatException('Invalid income and expenses response.');
    }
    return IncomeAndExpensesChartModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }
 Map<String, String> _authHeaders() {
    final storedToken = CacheHelper.sharedPreferences
        .getString(CacheHelper.authTokenKey)
        ?.trim();
    final token = (storedToken ?? '')
        .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
        .trim();
    return {if (token.isNotEmpty) 'Authorization': 'Bearer $token'};
  }
  Future<SalesAndReturnsChartModel> _fetchSalesAndReturnsChart() async {
    final response = await _apiConsumer.post(
      EndPoints.salesAndReturnsChart,
      body: {'AccountNo': null, 'AccountType': null, 'FinalAccount': null},
      options: Options(headers: _authHeaders()),
      
    );
    if (response is! Map || response.keys.any((key) => key is! String)) {
      throw const FormatException('Invalid sales and returns response.');
    }
    return SalesAndReturnsChartModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }
}
