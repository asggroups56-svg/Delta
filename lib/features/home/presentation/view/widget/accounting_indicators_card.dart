import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/home_dashboard_metrics.dart';
import '../cubit/home_dashboard_cubit.dart';
import '../cubit/home_dashboard_state.dart';
import 'home_dashboard_format.dart';

/// The financial pulse of the accounting workspace.
///
/// It reuses the same live snapshot as the home dashboard (shared [HomeRepo]
/// cache), so the numbers here can never drift from the rest of the app while
/// presenting them in an accounting-first reading: net cash flow, revenue,
/// expenses, margin and sales in one compact executive card.
class AccountingIndicatorsCard extends StatelessWidget {
  const AccountingIndicatorsCard({super.key, required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeDashboardCubit, HomeDashboardState>(
      builder: (context, state) {
        final metrics = state.metrics;
        if (metrics == null) {
          if (state.showError) {
            return _IndicatorsErrorCard(onRetry: onRefresh);
          }
          return const _IndicatorsSkeleton();
        }
        return _IndicatorsView(
          metrics: metrics,
          isRefreshing: state.isRefreshing,
          onRefresh: onRefresh,
        );
      },
    );
  }
}

class _IndicatorsView extends StatelessWidget {
  const _IndicatorsView({
    required this.metrics,
    required this.isRefreshing,
    required this.onRefresh,
  });

  final HomeDashboardMetrics metrics;
  final bool isRefreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final currency = HomeDashboardFormat.currency(isArabic: isArabic);
    final netFlow = metrics.netCashFlow;
    final isPositive = netFlow >= 0;
    final year = DateTime.now().year;
    final marginIsPositive = metrics.netMargin >= 0;

    final indicators = <_IndicatorData>[
      _IndicatorData(
        label: isArabic ? 'إجمالي الإيرادات' : 'Total revenue',
        value: HomeDashboardFormat.moneyCompact(
          metrics.totalIncome,
          isArabic: isArabic,
        ),
        unit: currency,
        caption: metrics.incomeMoM == null
            ? (isArabic ? 'خلال السنة' : 'Year to date')
            : HomeDashboardFormat.signedPercent(metrics.incomeMoM!),
        icon: Icons.south_west_rounded,
        accent: const Color(0xFF34D399),
        captionPositive: true,
        captionLtr: true,
      ),
      _IndicatorData(
        label: isArabic ? 'إجمالي المصروفات' : 'Total expenses',
        value: HomeDashboardFormat.moneyCompact(
          metrics.totalExpenses,
          isArabic: isArabic,
        ),
        unit: currency,
        caption: metrics.expenseRatio == 0
            ? (isArabic ? 'خلال السنة' : 'Year to date')
            : HomeDashboardFormat.percent(metrics.expenseRatio),
        icon: Icons.north_east_rounded,
        accent: const Color(0xFFFB7185),
        captionPositive: false,
        captionLtr: true,
      ),
      _IndicatorData(
        label: isArabic ? 'صافي هامش الربح' : 'Net margin',
        value: metrics.netMargin.toStringAsFixed(1),
        unit: '%',
        caption: metrics.netMarginMoM == null
            ? (isArabic ? 'من الإيرادات' : 'of revenue')
            : HomeDashboardFormat.signedPercent(
                metrics.netMarginMoM!,
                suffix: 'pp',
              ),
        icon: Icons.donut_large_rounded,
        accent: marginIsPositive
            ? const Color(0xFF60A5FA)
            : const Color(0xFFFB7185),
        captionPositive: marginIsPositive,
        captionLtr: true,
      ),
      _IndicatorData(
        label: isArabic ? 'صافي المبيعات' : 'Net sales',
        value: HomeDashboardFormat.moneyCompact(
          metrics.totalNetSales,
          isArabic: isArabic,
        ),
        unit: currency,
        caption: metrics.returnRate == 0
            ? (isArabic ? 'خلال السنة' : 'Year to date')
            : HomeDashboardFormat.percent(metrics.returnRate),
        icon: Icons.payments_rounded,
        accent: const Color(0xFFFBBF24),
        captionPositive: metrics.returnRate == 0,
        captionLtr: true,
      ),
    ];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFF081631), Color(0xFF14306B), Color(0xFF1D4ED8)],
          stops: [0.0, 0.55, 1.0],
        ),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withValues(alpha: 0.30),
            blurRadius: 24,
            offset: const Offset(0, 11),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60.r,
            left: -45.r,
            child: _Glow(
              size: 170.r,
              color: const Color(0xFF38BDF8).withValues(alpha: 0.26),
            ),
          ),
          Positioned(
            bottom: -70.r,
            right: -40.r,
            child: _Glow(
              size: 160.r,
              color: const Color(0xFF10B981).withValues(alpha: 0.16),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(17.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34.r,
                      height: 34.r,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.20),
                            Colors.white.withValues(alpha: 0.08),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(11.r),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Icon(
                        Icons.insights_rounded,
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
                            isArabic
                                ? 'المؤشرات المالية'
                                : 'FINANCIAL INDICATORS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white.withValues(alpha: 0.92),
                              letterSpacing: 0.4,
                            ),
                          ),
                          Gap(2.h),
                          Text(
                            isArabic
                                ? 'قراءة حيّة من حركة الحسابات'
                                : 'Live from accounting movements',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 8.8.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _GlassPill(
                      icon: Icons.calendar_month_rounded,
                      label: isArabic ? 'سنة $year' : 'FY $year',
                    ),
                    Gap(6.w),
                    _RefreshButton(
                      isRefreshing: isRefreshing,
                      onTap: onRefresh,
                    ),
                  ],
                ),
                Gap(16.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? 'صافي التدفق النقدي' : 'Net cash flow',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.62),
                            ),
                          ),
                          Gap(4.h),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Directionality(
                              textDirection: ui.TextDirection.ltr,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${isPositive ? '+' : '−'}${HomeDashboardFormat.moneyFull(netFlow.abs(), isArabic: isArabic)}',
                                    style: TextStyle(
                                      fontSize: 27.sp,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: -0.9,
                                      height: 1.0,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Gap(5.w),
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 3.h),
                                    child: Text(
                                      currency,
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white.withValues(
                                          alpha: 0.62,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Gap(10.w),
                    _TrendPill(
                      delta: metrics.netCashFlowMoM,
                      isArabic: isArabic,
                    ),
                  ],
                ),
                Gap(12.h),
                SizedBox(
                  height: 58.h,
                  child: _IndicatorsSparkline(
                    values: metrics.netCashFlowSeries,
                  ),
                ),
                Gap(14.h),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
                Gap(13.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _MiniIndicator(data: indicators[0]),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: _MiniIndicator(data: indicators[1]),
                    ),
                  ],
                ),
                Gap(10.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _MiniIndicator(data: indicators[2]),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: _MiniIndicator(data: indicators[3]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IndicatorData {
  const _IndicatorData({
    required this.label,
    required this.value,
    required this.unit,
    required this.caption,
    required this.icon,
    required this.accent,
    required this.captionPositive,
    this.captionLtr = false,
  });

  final String label;
  final String value;
  final String unit;
  final String caption;
  final IconData icon;
  final Color accent;
  final bool captionPositive;
  final bool captionLtr;
}

class _MiniIndicator extends StatelessWidget {
  const _MiniIndicator({required this.data});

  final _IndicatorData data;

  @override
  Widget build(BuildContext context) {
    final captionColor = data.captionPositive
        ? const Color(0xFF6EE7B7)
        : Colors.white.withValues(alpha: 0.55);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(13.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20.r,
                height: 20.r,
                decoration: BoxDecoration(
                  color: data.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Icon(data.icon, size: 12.r, color: data.accent),
              ),
              Gap(6.w),
              Expanded(
                child: Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8.8.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.62),
                  ),
                ),
              ),
            ],
          ),
          Gap(6.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    data.value,
                    style: TextStyle(
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.4,
                      height: 1.0,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Gap(3.w),
                  Padding(
                    padding: EdgeInsets.only(bottom: 1.h),
                    child: Text(
                      data.unit,
                      style: TextStyle(
                        fontSize: 8.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Gap(3.h),
          if (data.captionLtr)
            Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Text(
                data.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 8.sp,
                  fontWeight: FontWeight.w600,
                  color: captionColor,
                ),
              ),
            )
          else
            Text(
              data.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 8.sp,
                fontWeight: FontWeight.w600,
                color: captionColor,
              ),
            ),
        ],
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.r, color: Colors.white.withValues(alpha: 0.72)),
          Gap(4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 8.2.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _RefreshButton extends StatelessWidget {
  const _RefreshButton({required this.isRefreshing, required this.onTap});

  final bool isRefreshing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          width: 30.r,
          height: 30.r,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: isRefreshing
              ? Padding(
                  padding: EdgeInsets.all(8.r),
                  child: const CircularProgressIndicator(
                    strokeWidth: 1.8,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Icon(
                  Icons.refresh_rounded,
                  size: 16.r,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
        ),
      ),
    );
  }
}

class _TrendPill extends StatelessWidget {
  const _TrendPill({required this.delta, required this.isArabic});

  final double? delta;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    if (delta == null) return const SizedBox.shrink();

    final isUp = delta! >= 0;
    final color = isUp ? const Color(0xFF6EE7B7) : const Color(0xFFFDA4AF);
    final background = isUp
        ? const Color(0xFF10B981).withValues(alpha: 0.18)
        : const Color(0xFFF43F5E).withValues(alpha: 0.18);
    final border = isUp
        ? const Color(0xFF34D399).withValues(alpha: 0.35)
        : const Color(0xFFFB7185).withValues(alpha: 0.35);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11.r),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            size: 13.r,
            color: color,
          ),
          Gap(4.w),
          Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Text(
              HomeDashboardFormat.signedPercent(delta!),
              style: TextStyle(
                fontSize: 9.5.sp,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IndicatorsSparkline extends StatelessWidget {
  const _IndicatorsSparkline({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        return CustomPaint(
          painter: _SparklinePainter(values: values, progress: progress),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.values, required this.progress});

  final List<double> values;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.width <= 0 || size.height <= 0) return;

    const lineColor = Color(0xFF67E8F9);
    const fillColor = Color(0xFF22D3EE);

    final minValue = math.min(0.0, values.reduce((a, b) => a < b ? a : b));
    final maxValue = math.max(0.0, values.reduce((a, b) => a > b ? a : b));
    final range = maxValue - minValue;
    final safeRange = range == 0 ? 1.0 : range;
    final zeroY = size.height - ((0 - minValue) / safeRange) * size.height;

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    for (final fraction in const [0.0, 0.5, 1.0]) {
      final y = fraction * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = <Offset>[];
    for (var index = 0; index < values.length; index++) {
      final x = (index / (values.length - 1)) * size.width;
      final y =
          size.height - ((values[index] - minValue) / safeRange) * size.height;
      points.add(Offset(x, y.clamp(0.0, size.height).toDouble()));
    }

    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(
        0,
        0,
        size.width * progress.clamp(0.0, 1.0).toDouble(),
        size.height,
      ),
    );

    final path = _smoothPath(points);
    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, zeroY)
      ..lineTo(points.first.dx, zeroY)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fillColor.withValues(alpha: 0.28),
          fillColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    final last = points.last;
    canvas.drawCircle(
      last,
      5.r,
      Paint()..color = lineColor.withValues(alpha: 0.18),
    );
    canvas.drawCircle(last, 2.6.r, Paint()..color = lineColor);

    canvas.restore();
  }

  Path _smoothPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (var index = 0; index < points.length - 1; index++) {
      final p0 = points[index == 0 ? 0 : index - 1];
      final p1 = points[index];
      final p2 = points[index + 1];
      final p3 =
          points[index + 2 < points.length ? index + 2 : points.length - 1];

      final cp1 = Offset(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
      );
      final cp2 = Offset(
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
      );

      path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
    }

    return path;
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.values != values;
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}

class _IndicatorsSkeleton extends StatelessWidget {
  const _IndicatorsSkeleton();

  @override
  Widget build(BuildContext context) {
    final base = Colors.white.withValues(alpha: 0.08);

    Widget block({required double width, required double height, double r = 8}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(r.r),
        ),
      );
    }

    return Container(
      height: 250.h,
      padding: EdgeInsets.all(17.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFF081631), Color(0xFF14306B), Color(0xFF1D4ED8)],
        ),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              block(width: 34.r, height: 34.r, r: 11),
              Gap(10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  block(width: 120.w, height: 10.h),
                  Gap(6.h),
                  block(width: 80.w, height: 8.h),
                ],
              ),
            ],
          ),
          Gap(18.h),
          block(width: 90.w, height: 9.h),
          Gap(8.h),
          block(width: 180.w, height: 24.h),
          Gap(16.h),
          Expanded(child: block(width: double.infinity, height: 999)),
        ],
      ),
    );
  }
}

class _IndicatorsErrorCard extends StatelessWidget {
  const _IndicatorsErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColor.borderColor(context).withValues(
            alpha: isDark ? 0.75 : 0.9,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: const Color(0xFFDC2626).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.query_stats_rounded,
              size: 19.r,
              color: const Color(0xFFDC2626),
            ),
          ),
          Gap(11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'تعذر تحميل المؤشرات المالية'
                      : 'Could not load financial indicators',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColor.titleFormFiledColor(context),
                  ),
                ),
                Gap(2.h),
                Text(
                  isArabic
                      ? 'تحقق من الاتصال ثم أعد المحاولة'
                      : 'Check the connection and try again',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: AppColor.darkTextColor(context),
                  ),
                ),
              ],
            ),
          ),
          Gap(8.w),
          TextButton(
            onPressed: onRetry,
            child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
          ),
        ],
      ),
    );
  }
}
