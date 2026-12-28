import 'package:equatable/equatable.dart';
import 'package:my_template/features/daily_movement/data/models/daily_movement_models.dart';

class DailyMovementState extends Equatable {
  final DailyMovementData data;
  final bool isRefreshing;
  final int refreshCount;

  const DailyMovementState({
    required this.data,
    this.isRefreshing = false,
    this.refreshCount = 0,
  });

  DailyMovementState copyWith({
    DailyMovementData? data,
    bool? isRefreshing,
    int? refreshCount,
  }) {
    return DailyMovementState(
      data: data ?? this.data,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshCount: refreshCount ?? this.refreshCount,
    );
  }

  @override
  List<Object?> get props => [data, isRefreshing, refreshCount];
}
