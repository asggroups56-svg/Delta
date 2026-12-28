import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_template/features/company/data/models/company_profile_data.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_profile_state.dart';

/// UI-only cubit for the dark Company Profile screen. Mock data now, API later.
class CompanyProfileCubit extends Cubit<CompanyProfileState> {
  CompanyProfileCubit()
    : super(const CompanyProfileState(data: CompanyProfileData.mock));

  Future<void> refresh() async {
    if (state.isRefreshing) return;
    emit(state.copyWith(isRefreshing: true));
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (isClosed) return;
    emit(
      CompanyProfileState(
        data: CompanyProfileData.mock,
        refreshCount: state.refreshCount + 1,
      ),
    );
  }
}
