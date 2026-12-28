import 'package:equatable/equatable.dart';
import 'package:my_template/features/company/data/models/company_profile_data.dart';

class CompanyProfileState extends Equatable {
  final CompanyProfileData data;
  final bool isRefreshing;
  final int refreshCount;

  const CompanyProfileState({
    required this.data,
    this.isRefreshing = false,
    this.refreshCount = 0,
  });

  CompanyProfileState copyWith({
    CompanyProfileData? data,
    bool? isRefreshing,
    int? refreshCount,
  }) {
    return CompanyProfileState(
      data: data ?? this.data,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshCount: refreshCount ?? this.refreshCount,
    );
  }

  @override
  List<Object?> get props => [data, isRefreshing, refreshCount];
}
