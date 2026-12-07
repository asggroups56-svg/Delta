import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_cubit.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_state.dart';
import 'package:my_template/features/home/presentation/view/widget/cash_flow_overview_card_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/home_section_header.dart';
import 'package:my_template/features/home/presentation/view/widget/net_sales_annual_card_widget.dart';

/// The annual performance area: one chart at a time, chosen with a segmented
/// control.
///
/// Both chart widgets stay mounted (and keep their selected month) so switching
/// tabs feels instant. They share the cached [HomeRepo] futures with the rest of
/// the dashboard, so no extra request is made.
class HomePerformanceSectionWidget extends StatefulWidget {
  const HomePerformanceSectionWidget({super.key});

  @override
  State<HomePerformanceSectionWidget> createState() =>
      _HomePerformanceSectionWidgetState();
}

class _HomePerformanceSectionWidgetState
    extends State<HomePerformanceSectionWidget> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final year = DateTime.now().year;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          eyebrow: isArabic ? 'تحليل الأداء' : 'Performance',
          title: isArabic ? 'المبيعات والتدفق النقدي' : 'Sales & cash flow',
          subtitle: isArabic
              ? 'قارن الإيرادات والمصروفات وصافي المبيعات شهراً بشهر.'
              : 'Compare revenue, expenses and net sales month by month.',
          trailing: Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: AppColor.primaryColor(context).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: AppColor.primaryColor(context).withValues(alpha: 0.16),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  size: 11.r,
                  color: AppColor.primaryColor(context),
                ),
                Gap(4.w),
                Text(
                  isArabic ? 'سنة $year' : 'FY $year',
                  style: TextStyle(
                    fontSize: 8.6.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primaryColor(context),
                  ),
                ),
              ],
            ),
          ),
        ),
        Gap(12.h),
        _PerformanceTabs(
          index: _tab,
          onChanged: (index) => setState(() => _tab = index),
        ),
        Gap(10.h),
        BlocBuilder<HomeDashboardCubit, HomeDashboardState>(
          builder: (context, state) {
            return AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Stack(
                children: [
                  Offstage(
                    offstage: _tab != 0,
                    child: NetSalesAnnualCardWidget(
                      key: ValueKey('sales-${state.refreshCount}'),
                    ),
                  ),
                  Offstage(
                    offstage: _tab != 1,
                    child: CashFlowOverviewCardWidget(
                      key: ValueKey('cash-${state.refreshCount}'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PerformanceTabs extends StatelessWidget {
  const _PerformanceTabs({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final primary = AppColor.primaryColor(context);

    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: AppColor.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(13.r),
        border: Border.all(color: AppColor.borderColor(context)),
      ),
      child: Row(
        children: [
          _PerformanceTab(
            label: isArabic ? 'المبيعات' : 'Sales',
            icon: Icons.show_chart_rounded,
            selected: index == 0,
            primary: primary,
            onTap: () => onChanged(0),
          ),
          _PerformanceTab(
            label: isArabic ? 'التدفق النقدي' : 'Cash flow',
            icon: Icons.swap_vert_rounded,
            selected: index == 1,
            primary: primary,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _PerformanceTab extends StatelessWidget {
  const _PerformanceTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selectedText = Colors.white;

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(vertical: 8.h),
            decoration: BoxDecoration(
              gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        primary.withValues(alpha: 0.95),
                        primary.withValues(alpha: 0.72),
                      ],
                    )
                  : null,
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: primary.withValues(alpha: 0.22),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 13.r,
                  color: selected
                      ? selectedText
                      : AppColor.darkTextColor(context),
                ),
                Gap(5.w),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    color: selected
                        ? selectedText
                        : AppColor.titleFormFiledColor(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
