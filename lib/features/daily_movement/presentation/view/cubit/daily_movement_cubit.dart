import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_template/features/daily_movement/data/models/daily_movement_models.dart';
import 'package:my_template/features/daily_movement/presentation/view/cubit/daily_movement_state.dart';

/// UI-only cubit for the Daily Movement screen. Mock data now, API later.
class DailyMovementCubit extends Cubit<DailyMovementState> {
  DailyMovementCubit()
    : super(const DailyMovementState(data: DailyMovementData.mock));

  Future<void> refresh() async {
    if (state.isRefreshing) return;
    emit(state.copyWith(isRefreshing: true));
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (isClosed) return;
    emit(
      DailyMovementState(
        data: DailyMovementData.mock,
        refreshCount: state.refreshCount + 1,
      ),
    );
  }
}
