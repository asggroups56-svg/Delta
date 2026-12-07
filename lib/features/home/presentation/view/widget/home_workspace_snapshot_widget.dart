import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/navigator_methods.dart';
import 'package:my_template/features/company/data/models/company_model.dart';
import 'package:my_template/features/company/data/models/journal_config.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_cubit.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_state.dart';

/// A grounded snapshot of the active company: fiscal period, currency, tax
/// registration, database and journal behaviour.
///
/// These are the settings that silently affect every number on the dashboard,
/// so surfacing them makes the screen feel like a real ERP home rather than a
/// chart gallery.
class HomeWorkspaceSnapshotWidget extends StatelessWidget {
  const HomeWorkspaceSnapshotWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompanyCubit, CompanyState>(
      builder: (context, state) {
        final company = state.status.isSuccess
            ? state.status.data?.first
            : null;
        return _WorkspaceSnapshotView(company: company);
      },
    );
  }
}

class _WorkspaceSnapshotView extends StatelessWidget {
  const _WorkspaceSnapshotView({required this.company});

  final CompanyModel? company;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = AppColor.primaryColor(context);
    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);

    final name = isArabic
        ? (company?.companyName ?? company?.companyEname ?? 'دلتا ASG')
        : (company?.companyEname ?? company?.companyName ?? 'Delta ASG');
    final rawDb = CacheHelper.sharedPreferences.getString(
      CacheHelper.connectionNameKey,
    );
    final database = (rawDb != null && rawDb.trim().isNotEmpty)
        ? rawDb.trim()
        : (isArabic ? 'غير محدد' : 'Not set');

    final currency = _firstNonEmpty([
      isArabic ? company?.currency : company?.ecurrency,
      company?.currency,
      company?.ecurrency,
      isArabic ? 'ر.س' : 'SAR',
    ]);

    final fiscalPeriod = _fiscalPeriod(company, isArabic);
    final taxReg = _valueOrDash(company?.taxReg, isArabic);
    final journal = _journalLabel(company?.journalConfig, isArabic);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColor.borderColor(context)),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF0F172A,
            ).withValues(alpha: isDark ? 0.22 : 0.045),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primary, AppColor.secondAppColor(context)],
                  ),
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Icon(
                  Icons.apartment_rounded,
                  size: 18.r,
                  color: Colors.white,
                ),
              ),
              Gap(10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w900,
                        color: foreground,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Gap(2.h),
                    Row(
                      children: [
                        Icon(Icons.storage_rounded, size: 9.r, color: muted),
                        Gap(4.w),
                        Flexible(
                          child: Text(
                            database,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 8.8.sp,
                              fontWeight: FontWeight.w600,
                              color: muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Gap(6.w),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  // onTap: () => NavigatorMethods.pushNamed(
                  //   context,
                  //   RoutesName.companyProfileScreen,
                  // ),
                  borderRadius: BorderRadius.circular(9.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(9.r),
                      border: Border.all(
                        color: primary.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isArabic ? 'الملف' : 'Profile',
                          style: TextStyle(
                            fontSize: 8.6.sp,
                            fontWeight: FontWeight.w800,
                            color: primary,
                          ),
                        ),
                        Gap(3.w),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 11.r,
                          color: primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Gap(12.h),
          Divider(height: 1, color: AppColor.borderColor(context)),
          Gap(12.h),
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  icon: Icons.calendar_month_rounded,
                  color: const Color(0xFF2563EB),
                  label: isArabic ? 'السنة المالية' : 'Fiscal year',
                  value: fiscalPeriod,
                ),
              ),
              Gap(9.w),
              Expanded(
                child: _InfoTile(
                  icon: Icons.payments_rounded,
                  color: const Color(0xFF059669),
                  label: isArabic ? 'العملة' : 'Currency',
                  value: currency,
                ),
              ),
            ],
          ),
          Gap(9.h),
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  icon: Icons.badge_rounded,
                  color: const Color(0xFFD97706),
                  label: isArabic ? 'الرقم الضريبي' : 'Tax number',
                  value: taxReg,
                ),
              ),
              Gap(9.w),
              Expanded(
                child: _InfoTile(
                  icon: Icons.menu_book_rounded,
                  color: const Color(0xFF7C3AED),
                  label: isArabic ? 'إعداد اليومية' : 'Journal setup',
                  value: journal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fiscalPeriod(CompanyModel? company, bool isArabic) {
    final begin = company?.fiscalYearBegin;
    final end = company?.fiscalYearEnd;
    if (begin == null && end == null) {
      return isArabic ? 'غير محدد' : 'Not set';
    }

    final locale = isArabic ? 'ar' : 'en';
    final format = DateFormat('d MMM yyyy', locale);
    if (begin != null && end != null) {
      return '${format.format(begin)} – ${format.format(end)}';
    }
    return format.format((begin ?? end)!);
  }

  String _valueOrDash(String? value, bool isArabic) {
    if (value == null || value.trim().isEmpty) {
      return isArabic ? 'غير محدد' : 'Not set';
    }
    return value.trim();
  }

  String _journalLabel(JournalConfig? config, bool isArabic) {
    if (config == null || config.id == null) {
      return isArabic ? 'افتراضي' : 'Default';
    }

    final currency = config.usesCurrency
        ? (isArabic ? 'بعملة' : 'Multi-currency')
        : (isArabic ? 'بعملة أساسية' : 'Base currency');
    final centers = switch (config.costCenters) {
      CostCenterMode.multiple =>
        isArabic ? 'مراكز تكلفة متعددة' : 'Multiple cost centers',
      CostCenterMode.single =>
        isArabic ? 'مركز تكلفة واحد' : 'Single cost center',
      CostCenterMode.none => isArabic ? 'بدون مراكز تكلفة' : 'No cost centers',
    };
    return '$currency · $centers';
  }

  static String _firstNonEmpty(Iterable<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) return value.trim();
    }
    return '';
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColor.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(11.r),
        border: Border.all(color: AppColor.borderColor(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 24.r,
            height: 24.r,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(7.r),
            ),
            child: Icon(icon, size: 12.r, color: color),
          ),
          Gap(7.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 7.4.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColor.darkTextColor(context),
                  ),
                ),
                Gap(1.h),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8.8.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColor.titleFormFiledColor(context),
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
