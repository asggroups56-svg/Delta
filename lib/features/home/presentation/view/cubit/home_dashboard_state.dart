import 'package:equatable/equatable.dart';

import '../../../data/models/home_dashboard_metrics.dart';

class HomeDashboardState extends Equatable {
  final HomeDashboardMetrics? metrics;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;

  /// Increments on every forced refresh so data widgets that fetch on their
  /// own (the two chart cards) can be rebuilt with the fresh cached data.
  final int refreshCount;

  const HomeDashboardState({
    this.metrics,
    this.isLoading = false,
    this.isRefreshing = false,
    this.errorMessage,
    this.refreshCount = 0,
  });

  bool get hasMetrics => metrics != null;

  bool get showSkeleton => metrics == null && errorMessage == null;

  bool get showError => metrics == null && errorMessage != null;

  HomeDashboardState copyWith({
    HomeDashboardMetrics? metrics,
    bool? isLoading,
    bool? isRefreshing,
    String? errorMessage,
    int? refreshCount,
    bool clearError = false,
  }) {
    return HomeDashboardState(
      metrics: metrics ?? this.metrics,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      refreshCount: refreshCount ?? this.refreshCount,
    );
  }

  @override
  List<Object?> get props => [
    metrics,
    isLoading,
    isRefreshing,
    errorMessage,
    refreshCount,
  ];
}
