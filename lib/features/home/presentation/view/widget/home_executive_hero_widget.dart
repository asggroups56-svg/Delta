import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_cubit.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_state.dart';
import 'package:my_template/features/home/data/models/home_dashboard_metrics.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_cubit.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_state.dart';
import 'package:my_template/features/home/presentation/view/widget/home_dashboard_format.dart';

/// Executive cash-flow hero built from the live dashboard snapshot.
class HomeExecutiveHeroWidget extends StatelessWidget {
  const HomeExecutiveHeroWidget({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeDashboardCubit, HomeDashboardState>(
      builder: (context, state) {
        if (state.showError) {
          return _HeroErrorCard(onRetry: onRetry);
        }

        final metrics = state.metrics;
        if (metrics == null) {
          return const _HeroSkeleton();
        }

        return BlocBuilder<CompanyCubit, CompanyState>(
          builder: (context, companyState) {
            final isArabic = context.locale.languageCode == 'ar';
            final company = companyState.status.isSuccess
                ? companyState.status.data?.first
                : null;
            final companyName = isArabic
                ? (company?.companyName ?? 'دلتا ASG')
                : (company?.companyEname ??
                      company?.companyName ??
                      'Delta ASG');
            final rawDb = CacheHelper.sharedPreferences.getString(
              CacheHelper.connectionNameKey,
            );
            final dbName = (rawDb != null && rawDb.trim().isNotEmpty)
                ? rawDb.trim()
                : (company?.companyName ?? 'Delta_DB');

            return HomeExecutiveHeroView(
              metrics: metrics,
              companyName: companyName,
              databaseName: dbName,
              isRefreshing: state.isRefreshing,
            );
          },
        );
      },
    );
  }
}

class HomeExecutiveHeroView extends StatelessWidget {
  const HomeExecutiveHeroView({
    super.key,
    required this.metrics,
    required this.companyName,
    required this.databaseName,
    this.isRefreshing = false,
  });

  final HomeDashboardMetrics metrics;
  final String companyName;
  final String databaseName;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final currency = HomeDashboardFormat.currency(isArabic: isArabic);
    final netFlow = metrics.netCashFlow;
    final isPositive = netFlow >= 0;
    final year = DateTime.now().year;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A1A3A), Color(0xFF122C67), Color(0xFF1E40AF)],
          stops: [0.0, 0.55, 1.0],
        ),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E40AF).withValues(alpha: 0.32),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: const Color(0xFF0A1A3A).withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: const _HeroGridPainter()),
          ),
          Positioned(
            top: -70.r,
            right: -55.r,
            child: _Glow(
              size: 190.r,
              color: const Color(0xFF38BDF8).withValues(alpha: 0.30),
            ),
          ),
          Positioned(
            bottom: -85.r,
            left: -65.r,
            child: _Glow(
              size: 190.r,
              color: const Color(0xFF10B981).withValues(alpha: 0.18),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _GlassPill(
                      icon: Icons.bolt_rounded,
                      label: isArabic ? 'ملخص تنفيذي' : 'EXECUTIVE SNAPSHOT',
                      highlight: true,
                    ),
                    const Spacer(),
                    _GlassPill(
                      icon: Icons.calendar_month_rounded,
                      label: isArabic ? 'سنة $year' : 'FY $year',
                    ),
                    Gap(6.w),
                    _GlassPill(icon: Icons.payments_outlined, label: currency),
                  ],
                ),
                Gap(18.h),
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
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.66),
                              letterSpacing: 0.2,
                            ),
                          ),
                          Gap(4.h),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${isPositive ? '+' : '−'}${HomeDashboardFormat.moneyFull(netFlow.abs(), isArabic: isArabic)}',
                                  style: TextStyle(
                                    fontSize: 28.sp,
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
                                      fontSize: 10.5.sp,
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
                        ],
                      ),
                    ),
                    Gap(10.w),
                    _HeroTrendPill(
                      delta: metrics.netCashFlowMoM,
                      isArabic: isArabic,
                    ),
                  ],
                ),
                Gap(14.h),
                SizedBox(
                  height: 72.h,
                  child: _HomeSparkline(
                    values: metrics.netCashFlowSeries,
                    lineColor: const Color(0xFF67E8F9),
                    fillColor: const Color(0xFF22D3EE),
                    negativeColor: const Color(0xFFFB7185),
                  ),
                ),
                Gap(5.h),
                _SparklineMonthLabels(isArabic: isArabic),
                Gap(12.h),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
                Gap(12.h),
                Row(
                  children: [
                    Expanded(
                      child: _HeroMetric(
                        label: isArabic ? 'الإيرادات' : 'Revenue',
                        value: HomeDashboardFormat.moneyFull(
                          metrics.totalIncome,
                          isArabic: isArabic,
                        ),
                        currency: currency,
                        delta: metrics.incomeMoM,
                        color: const Color(0xFF6EE7B7),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 38.h,
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                    Gap(14.w),
                    Expanded(
                      child: _HeroMetric(
                        label: isArabic ? 'المصروفات' : 'Expenses',
                        value: HomeDashboardFormat.moneyFull(
                          metrics.totalExpenses,
                          isArabic: isArabic,
                        ),
                        currency: currency,
                        delta: metrics.expensesMoM,
                        color: const Color(0xFFFDA4AF),
                        invertDeltaColor: true,
                      ),
                    ),
                  ],
                ),
                Gap(12.h),
                Row(
                  children: [
                    Container(
                      width: 20.r,
                      height: 20.r,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(7.r),
                      ),
                      child: Icon(
                        Icons.business_rounded,
                        size: 11.r,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                    Gap(6.w),
                    Expanded(
                      child: Text(
                        '$companyName · $databaseName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8.8.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.48),
                        ),
                      ),
                    ),
                    _OnlineStatus(
                      isArabic: isArabic,
                      isRefreshing: isRefreshing,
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

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: highlight ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: highlight ? 0.22 : 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 11.r,
            color: Colors.white.withValues(alpha: highlight ? 0.95 : 0.72),
          ),
          Gap(4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 8.2.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white.withValues(alpha: highlight ? 0.95 : 0.72),
              letterSpacing: highlight ? 0.5 : 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroTrendPill extends StatelessWidget {
  const _HeroTrendPill({required this.delta, required this.isArabic});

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
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11.r),
        border: Border.all(color: border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                size: 13.r,
                color: color,
              ),
              Gap(4.w),
              Text(
                HomeDashboardFormat.signedPercent(delta!),
                style: TextStyle(
                  fontSize: 9.8.sp,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          Gap(1.h),
          Text(
            isArabic ? 'مقابل الشهر السابق' : 'vs last month',
            style: TextStyle(
              fontSize: 7.2.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.48),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    required this.currency,
    required this.color,
    this.delta,
    this.invertDeltaColor = false,
  });

  final String label;
  final String value;
  final String currency;
  final Color color;
  final double? delta;
  final bool invertDeltaColor;

  @override
  Widget build(BuildContext context) {
    final isUp = (delta ?? 0) >= 0;
    final isGood = invertDeltaColor ? !isUp : isUp;
    final deltaColor = isGood
        ? const Color(0xFF6EE7B7)
        : const Color(0xFFFDA4AF);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 5.r,
              height: 5.r,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            Gap(5.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.2.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.60),
              ),
            ),
          ],
        ),
        Gap(3.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.2,
                  height: 1.0,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Gap(3.w),
              Padding(
                padding: EdgeInsets.only(bottom: 1.h),
                child: Text(
                  currency,
                  style: TextStyle(
                    fontSize: 7.5.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.46),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (delta != null) ...[
          Gap(3.h),
          Row(
            children: [
              Icon(
                isUp
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 10.r,
                color: deltaColor,
              ),
              Gap(3.w),
              Flexible(
                child: Text(
                  HomeDashboardFormat.signedPercent(delta!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 7.8.sp,
                    fontWeight: FontWeight.w700,
                    color: deltaColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _OnlineStatus extends StatelessWidget {
  const _OnlineStatus({required this.isArabic, required this.isRefreshing});

  final bool isArabic;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isRefreshing)
          SizedBox(
            width: 8.r,
            height: 8.r,
            child: const CircularProgressIndicator(
              strokeWidth: 1.4,
              color: Color(0xFF6EE7B7),
            ),
          )
        else
          Container(
            width: 6.r,
            height: 6.r,
            decoration: const BoxDecoration(
              color: Color(0xFF34D399),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF34D399),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        Gap(5.w),
        Text(
          isRefreshing
              ? (isArabic ? 'جارٍ التحديث' : 'Syncing')
              : (isArabic ? 'متصل' : 'Online'),
          style: TextStyle(
            fontSize: 8.2.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF6EE7B7),
          ),
        ),
      ],
    );
  }
}

class _SparklineMonthLabels extends StatelessWidget {
  const _SparklineMonthLabels({required this.isArabic});

  final bool isArabic;

  static const List<int> _indices = [0, 4, 8, 11];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const labelWidth = 52.0;

        return SizedBox(
          height: 12.h,
          child: Stack(
            children: [
              for (final index in _indices)
                Positioned(
                  left: ((index / 11) * width - labelWidth / 2)
                      .clamp(0.0, math.max(0.0, width - labelWidth))
                      .toDouble(),
                  width: labelWidth,
                  child: Text(
                    HomeDashboardFormat.monthShort(
                      index + 1,
                      isArabic: isArabic,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      fontSize: 7.2.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.42),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeSparkline extends StatelessWidget {
  const _HomeSparkline({
    required this.values,
    required this.lineColor,
    required this.fillColor,
    required this.negativeColor,
  });

  final List<double> values;
  final Color lineColor;
  final Color fillColor;
  final Color negativeColor;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        return CustomPaint(
          painter: _SparklinePainter(
            values: values,
            progress: progress,
            lineColor: lineColor,
            fillColor: fillColor,
            negativeColor: negativeColor,
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.values,
    required this.progress,
    required this.lineColor,
    required this.fillColor,
    required this.negativeColor,
  });

  final List<double> values;
  final double progress;
  final Color lineColor;
  final Color fillColor;
  final Color negativeColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.width <= 0 || size.height <= 0) return;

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

    final zeroPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..strokeWidth = 1;
    _drawDashedLine(
      canvas,
      Offset(0, zeroY),
      Offset(size.width, zeroY),
      zeroPaint,
    );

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
          fillColor.withValues(alpha: 0.30),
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
      6.r,
      Paint()..color = lineColor.withValues(alpha: 0.18),
    );
    canvas.drawCircle(last, 3.r, Paint()..color = lineColor);
    canvas.drawCircle(last, 1.3.r, Paint()..color = const Color(0xFF0A1A3A));

    canvas.restore();
  }

  void _drawDashedLine(Canvas canvas, Offset from, Offset to, Paint paint) {
    const dashWidth = 3.0;
    const dashGap = 4.0;
    final distance = (to - from).distance;
    final direction = (to - from) / distance;
    var travelled = 0.0;

    while (travelled < distance) {
      final start = from + direction * travelled;
      final end =
          from +
          direction * math.min(travelled + dashWidth, distance).toDouble();
      canvas.drawLine(start, end, paint);
      travelled += dashWidth + dashGap;
    }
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
    return oldDelegate.progress != progress ||
        oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor;
  }
}

class _HeroGridPainter extends CustomPainter {
  const _HeroGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1;

    for (var index = 1; index < 4; index++) {
      final y = size.height * index / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (var index = 1; index < 4; index++) {
      final x = size.width * index / 4;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A1A3A), Color(0xFF122C67), Color(0xFF1E40AF)],
        ),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SkeletonBar(width: 110.w, height: 18.h, radius: 9.r),
              const Spacer(),
              _SkeletonBar(width: 54.w, height: 18.h, radius: 9.r),
            ],
          ),
          Gap(24.h),
          _SkeletonBar(width: 84.w, height: 10.h, radius: 5.r),
          Gap(8.h),
          _SkeletonBar(width: 190.w, height: 30.h, radius: 9.r),
          Gap(20.h),
          _SkeletonBar(width: double.infinity, height: 70.h, radius: 12.r),
          Gap(18.h),
          Row(
            children: [
              Expanded(
                child: _SkeletonBar(
                  width: double.infinity,
                  height: 34.h,
                  radius: 8.r,
                ),
              ),
              Gap(14.w),
              Expanded(
                child: _SkeletonBar(
                  width: double.infinity,
                  height: 34.h,
                  radius: 8.r,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.width,
    required this.height,
    required this.radius,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _HeroErrorCard extends StatelessWidget {
  const _HeroErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A1A3A), Color(0xFF122C67), Color(0xFF1E40AF)],
        ),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13.r),
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),
          Gap(14.h),
          Text(
            isArabic
                ? 'تعذر تحميل الملخص المالي'
                : 'Could not load your financial snapshot',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          Gap(5.h),
          Text(
            isArabic
                ? 'تحقق من الاتصال ثم حاول مرة أخرى.'
                : 'Check your connection and try again.',
            style: TextStyle(
              fontSize: 10.5.sp,
              color: Colors.white.withValues(alpha: 0.68),
            ),
          ),
          Gap(14.h),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
              textStyle: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w800,
              ),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
            ),
          ),
        ],
      ),
    );
  }
}
