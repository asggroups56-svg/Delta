import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/home/data/models/home_dashboard_metrics.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_cubit.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_state.dart';
import 'package:my_template/features/home/presentation/view/widget/home_dashboard_format.dart';

/// Four compact financial metrics that complement the hero.
class HomeKpiGridWidget extends StatelessWidget {
  const HomeKpiGridWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeDashboardCubit, HomeDashboardState>(
      builder: (context, state) {
        final metrics = state.metrics;
        if (metrics == null) {
          if (state.showError) return const SizedBox.shrink();
          return const _KpiSkeletonGrid();
        }
        return HomeKpiGridView(metrics: metrics);
      },
    );
  }
}

class HomeKpiGridView extends StatelessWidget {
  const HomeKpiGridView({super.key, required this.metrics});

  final HomeDashboardMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final currency = HomeDashboardFormat.currency(isArabic: isArabic);
    final marginIsPositive = metrics.netMargin >= 0;

    final cards = <_KpiCardData>[
      _KpiCardData(
        label: isArabic ? 'صافي المبيعات' : 'Net sales',
        value: HomeDashboardFormat.moneyCompact(
          metrics.totalNetSales,
          isArabic: isArabic,
        ),
        unit: currency,
        icon: Icons.payments_rounded,
        accent: const Color(0xFF059669),
        trend: metrics.netSalesMoM,
        trendGoodWhenUp: true,
        footer: const _KpiBars(),
        footerCaption: isArabic ? 'السنة المالية' : 'Fiscal year',
      ),
      _KpiCardData(
        label: isArabic ? 'المتوسط الشهري' : 'Avg. per month',
        value: HomeDashboardFormat.moneyCompact(
          metrics.averageMonthlyNetSales,
          isArabic: isArabic,
        ),
        unit: currency,
        icon: Icons.stacked_line_chart_rounded,
        accent: const Color(0xFF2563EB),
        footer: const _KpiBars(),
        footerCaption:
            '${metrics.activeSalesMonths} ${isArabic ? 'شهر' : 'mo'}',
      ),
      _KpiCardData(
        label: isArabic ? 'مرتجعات المبيعات' : 'Sales returns',
        value: HomeDashboardFormat.moneyCompact(
          metrics.totalSalesReturns,
          isArabic: isArabic,
        ),
        unit: currency,
        icon: Icons.assignment_return_rounded,
        accent: const Color(0xFFE11D48),
        trend: metrics.salesReturnsMoM,
        trendGoodWhenUp: false,
        footer: _KpiProgress(value: (metrics.returnRate / 100).clamp(0.0, 1.0)),
        footerCaption: HomeDashboardFormat.percent(metrics.returnRate),
      ),
      _KpiCardData(
        label: isArabic ? 'هامش الربح النقدي' : 'Net margin',
        value: '${metrics.netMargin.toStringAsFixed(1)}%',
        icon: Icons.donut_large_rounded,
        accent: marginIsPositive
            ? const Color(0xFF7C3AED)
            : const Color(0xFFDC2626),
        trend: metrics.netMarginMoM,
        trendGoodWhenUp: true,
        trendSuffix: 'pp',
        footer: _KpiProgress(
          value: (metrics.netMargin.abs() / 100).clamp(0.0, 1.0),
        ),
        footerCaption: isArabic ? 'هامش' : 'margin',
      ),
    ];

    final bars = metrics.netSalesSeries;

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
        mainAxisExtent: 120.h,
      ),
      itemBuilder: (context, index) {
        return _KpiCard(
          data: cards[index],
          sparkline: (cards[index].footer is _KpiBars) ? bars : null,
        );
      },
    );
  }
}

class _KpiCardData {
  const _KpiCardData({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.footer,
    required this.footerCaption,
    this.unit,
    this.trend,
    this.trendGoodWhenUp = true,
    this.trendSuffix,
  });

  final String label;
  final String value;
  final String? unit;
  final IconData icon;
  final Color accent;
  final Widget footer;
  final String footerCaption;
  final double? trend;
  final bool trendGoodWhenUp;
  final String? trendSuffix;
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.data, this.sparkline});

  final _KpiCardData data;
  final List<double>? sparkline;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = AppColor.cardColor(context);
    final borderColor = AppColor.borderColor(context);
    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);
    final accent = data.accent;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cardColor,
            Color.lerp(cardColor, accent, isDark ? 0.11 : 0.035) ?? cardColor,
          ],
        ),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color:
              Color.lerp(borderColor, accent, isDark ? 0.32 : 0.16) ??
              borderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF0F172A,
            ).withValues(alpha: isDark ? 0.24 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: Container(
              height: 2.5.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent, accent.withValues(alpha: 0.10)],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 11.h),
            child: _KpiAccentScope(
              accent: accent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 29.r,
                        height: 29.r,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.18 : 0.10),
                          borderRadius: BorderRadius.circular(9.r),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Icon(data.icon, size: 15.r, color: accent),
                      ),
                      const Spacer(),
                      _KpiTrendChip(data: data),
                    ],
                  ),
                  const Spacer(),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          data.value,
                          style: TextStyle(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w900,
                            color: foreground,
                            letterSpacing: -0.4,
                            height: 1.0,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (data.unit != null) ...[
                          Gap(3.w),
                          Padding(
                            padding: EdgeInsets.only(bottom: 1.h),
                            child: Text(
                              data.unit!,
                              style: TextStyle(
                                fontSize: 7.8.sp,
                                fontWeight: FontWeight.w700,
                                color: muted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Gap(2.h),
                  Text(
                    data.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.8.sp,
                      fontWeight: FontWeight.w700,
                      color: muted,
                    ),
                  ),
                  Gap(7.h),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 14.h,
                          child: sparkline == null
                              ? data.footer
                              : _KpiBars(values: sparkline),
                        ),
                      ),
                      Gap(6.w),
                      Flexible(
                        child: Text(
                          data.footerCaption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 7.8.sp,
                            fontWeight: FontWeight.w700,
                            color: muted.withValues(alpha: 0.80),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiTrendChip extends StatelessWidget {
  const _KpiTrendChip({required this.data});

  final _KpiCardData data;

  @override
  Widget build(BuildContext context) {
    final trend = data.trend;
    if (trend == null) return const SizedBox.shrink();

    final isUp = trend >= 0;
    final isGood = data.trendGoodWhenUp ? isUp : !isUp;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isGood
        ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
        : (isDark ? const Color(0xFFFDA4AF) : const Color(0xFFBE123C));
    final background = isGood
        ? (isDark
              ? const Color(0xFF10B981).withValues(alpha: 0.16)
              : const Color(0xFFECFDF5))
        : (isDark
              ? const Color(0xFFF43F5E).withValues(alpha: 0.16)
              : const Color(0xFFFFF1F2));

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 9.r,
            color: textColor,
          ),
          Gap(2.w),
          Text(
            HomeDashboardFormat.signedPercent(
              trend,
              suffix: data.trendSuffix ?? '%',
            ),
            style: TextStyle(
              fontSize: 7.8.sp,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiBars extends StatelessWidget {
  const _KpiBars({this.values});

  final List<double>? values;

  static const List<double> _sample = [
    0.42,
    0.56,
    0.48,
    0.70,
    0.62,
    0.80,
    0.74,
    0.92,
    0.85,
    0.68,
    0.78,
    1.0,
  ];

  @override
  Widget build(BuildContext context) {
    final accent = _sampleColor(context);
    final data = values ?? _sample;
    final maxValue = data
        .map((value) => value.abs())
        .fold<double>(0, (max, value) => value > max ? value : max);
    final safeMax = maxValue == 0 ? 1.0 : maxValue;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var index = 0; index < data.length; index++) ...[
          if (index > 0) SizedBox(width: 2.w),
          Expanded(
            child: Container(
              height: (4 + (10 * (data[index].abs() / safeMax))).h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    accent.withValues(
                      alpha: 0.35 + (0.55 * index / (data.length - 1)),
                    ),
                    accent.withValues(alpha: 0.16),
                  ],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(2.r)),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Color _sampleColor(BuildContext context) {
    // The sparkline colour follows the card accent, passed through the
    // inherited accent via the nearest _KpiCard. The fallback keeps the
    // sample preview readable in isolation.
    final accent = _KpiAccentScope.maybeOf(context);
    return accent ?? AppColor.primaryColor(context);
  }
}

class _KpiProgress extends StatelessWidget {
  const _KpiProgress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final accent =
        _KpiAccentScope.maybeOf(context) ?? AppColor.primaryColor(context);
    final safeValue = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.r),
        child: LinearProgressIndicator(
          value: safeValue,
          minHeight: 4.r,
          backgroundColor: accent.withValues(alpha: 0.10),
          valueColor: AlwaysStoppedAnimation<Color>(accent),
        ),
      ),
    );
  }
}

class _KpiAccentScope extends InheritedWidget {
  const _KpiAccentScope({required this.accent, required super.child});

  final Color accent;

  static Color? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_KpiAccentScope>()
        ?.accent;
  }

  @override
  bool updateShouldNotify(_KpiAccentScope oldWidget) =>
      oldWidget.accent != accent;
}

class _KpiSkeletonGrid extends StatelessWidget {
  const _KpiSkeletonGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
        mainAxisExtent: 120.h,
      ),
      itemBuilder: (context, index) {
        return Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: AppColor.cardColor(context),
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColor.borderColor(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 29.r,
                height: 29.r,
                decoration: BoxDecoration(
                  color: AppColor.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(9.r),
                ),
              ),
              const Spacer(),
              Container(
                width: 80.w,
                height: 18.h,
                decoration: BoxDecoration(
                  color: AppColor.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
              Gap(6.h),
              Container(
                width: 56.w,
                height: 9.h,
                decoration: BoxDecoration(
                  color: AppColor.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
