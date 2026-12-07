import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/features/home/data/models/home_dashboard_metrics.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_cubit.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_state.dart';
import 'package:my_template/features/home/presentation/view/widget/home_dashboard_format.dart';

/// A short, data-driven read of the finance data with one clear next step.
class HomeInsightCardWidget extends StatelessWidget {
  const HomeInsightCardWidget({super.key, required this.onAskAi});

  final VoidCallback onAskAi;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeDashboardCubit, HomeDashboardState>(
      builder: (context, state) {
        final metrics = state.metrics;
        if (metrics == null) return const SizedBox.shrink();
        return _InsightCardView(metrics: metrics, onAskAi: onAskAi);
      },
    );
  }
}

class _InsightCardView extends StatelessWidget {
  const _InsightCardView({required this.metrics, required this.onAskAi});

  final HomeDashboardMetrics metrics;
  final VoidCallback onAskAi;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final currency = HomeDashboardFormat.currency(isArabic: isArabic);
    final margin = metrics.netMargin;
    final bestMonth = metrics.bestSalesMonth;
    final hasActivity = metrics.totalIncome != 0 || metrics.totalNetSales != 0;

    final (headline, toneColor) = hasActivity
        ? _headline(isArabic, margin)
        : (
            isArabic
                ? 'لا توجد حركة مالية مسجّلة بعد هذا العام.'
                : 'No financial activity recorded yet this year.',
            const Color(0xFFE2E8F0),
          );
    final (returnsTone, returnsColor) = _returnsTone(
      isArabic,
      metrics.returnRate,
    );
    final (expenseTone, expenseColor) = _expenseTone(
      isArabic,
      metrics.expenseRatio,
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
          stops: [0.0, 0.55, 1.0],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF312E81).withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60.r,
            left: -40.r,
            child: _Orb(
              size: 170.r,
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.32),
            ),
          ),
          Positioned(
            bottom: -70.r,
            right: -50.r,
            child: _Orb(
              size: 160.r,
              color: const Color(0xFF22D3EE).withValues(alpha: 0.18),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28.r,
                      height: 28.r,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFA78BFA), Color(0xFF22D3EE)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(9.r),
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 15.r,
                        color: Colors.white,
                      ),
                    ),
                    Gap(8.w),
                    Text(
                      isArabic ? 'ذكاء دلتا' : 'DELTA INTELLIGENCE',
                      style: TextStyle(
                        fontSize: 8.6.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white.withValues(alpha: 0.86),
                        letterSpacing: 1.0,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 7.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5.r,
                            height: 5.r,
                            decoration: const BoxDecoration(
                              color: Color(0xFF6EE7B7),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Gap(4.w),
                          Text(
                            isArabic ? 'مباشر' : 'LIVE',
                            style: TextStyle(
                              fontSize: 7.2.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white.withValues(alpha: 0.82),
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Gap(14.h),
                Text(
                  headline,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.3,
                    letterSpacing: -0.3,
                  ),
                ),
                Gap(4.h),
                Text(
                  hasActivity
                      ? (isArabic
                            ? 'هامش نقدي ${HomeDashboardFormat.percent(margin)} على إيرادات ${HomeDashboardFormat.moneyFull(metrics.totalIncome, isArabic: isArabic)} $currency.'
                            : '${HomeDashboardFormat.percent(margin)} cash margin on ${HomeDashboardFormat.moneyFull(metrics.totalIncome, isArabic: isArabic)} $currency in revenue.')
                      : (isArabic
                            ? 'أنشئ أول فاتورة أو قيد لتبدأ رؤى دلتا في العمل.'
                            : 'Create your first invoice or entry to unlock Delta insights.'),
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.62),
                    height: 1.35,
                  ),
                ),
                Gap(12.h),
                if (hasActivity) ...[
                  if (bestMonth != null)
                    _InsightRow(
                      icon: Icons.emoji_events_rounded,
                      color: toneColor,
                      title: isArabic
                          ? 'أفضل شهر: ${HomeDashboardFormat.monthLong(bestMonth.monthNumber, isArabic: isArabic)}'
                          : 'Best month: ${HomeDashboardFormat.monthLong(bestMonth.monthNumber, isArabic: isArabic)}',
                      value:
                          '${HomeDashboardFormat.moneyCompact(bestMonth.netSales, isArabic: isArabic)} $currency',
                    ),
                  Gap(8.h),
                  _InsightRow(
                    icon: Icons.assignment_return_rounded,
                    color: returnsColor,
                    title: returnsTone,
                    value: HomeDashboardFormat.percent(metrics.returnRate),
                  ),
                  Gap(8.h),
                  _InsightRow(
                    icon: Icons.pie_chart_rounded,
                    color: expenseColor,
                    title: expenseTone,
                    value: HomeDashboardFormat.percent(metrics.expenseRatio),
                  ),
                  Gap(14.h),
                ],
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onAskAi,
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 9.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 14.r,
                            color: const Color(0xFF4338CA),
                          ),
                          Gap(7.w),
                          Expanded(
                            child: Text(
                              isArabic
                                  ? 'اسأل دلتا AI عن هذه الأرقام'
                                  : 'Ask Delta AI about these numbers',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF312E81),
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14.r,
                            color: const Color(0xFF4338CA),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (String, Color) _headline(bool isArabic, double margin) {
    if (margin >= 25) {
      return (
        isArabic
            ? 'تدفق نقدي قوي — يمكنك التوسع بثقة.'
            : 'Strong cash flow — room to invest with confidence.',
        const Color(0xFF6EE7B7),
      );
    }
    if (margin >= 10) {
      return (
        isArabic
            ? 'هامش صحي، مع مساحة لتحسين المصروفات.'
            : 'A healthy margin, with room to trim expenses.',
        const Color(0xFF67E8F9),
      );
    }
    if (margin >= 0) {
      return (
        isArabic
            ? 'هامش ضيق — راقب المصروفات هذا الشهر.'
            : 'A thin margin — keep a close eye on spending.',
        const Color(0xFFFCD34D),
      );
    }
    return (
      isArabic
          ? 'المصروفات تتجاوز الإيرادات — راجع البنود الكبرى.'
          : 'Expenses are outpacing income — review the biggest items.',
      const Color(0xFFFDA4AF),
    );
  }

  (String, Color) _returnsTone(bool isArabic, double rate) {
    if (rate <= 2) {
      return (
        isArabic ? 'المرتجعات تحت السيطرة' : 'Returns are well contained',
        const Color(0xFF6EE7B7),
      );
    }
    if (rate <= 5) {
      return (
        isArabic
            ? 'المرتجعات ضمن المعدل الطبيعي'
            : 'Returns are within normal range',
        const Color(0xFF67E8F9),
      );
    }
    return (
      isArabic
          ? 'المرتجعات مرتفعة — راجع الجودة'
          : 'Returns are elevated — check quality',
      const Color(0xFFFDA4AF),
    );
  }

  (String, Color) _expenseTone(bool isArabic, double ratio) {
    if (ratio <= 60) {
      return (
        isArabic ? 'كفاءة تشغيلية جيدة' : 'Healthy operating efficiency',
        const Color(0xFF6EE7B7),
      );
    }
    if (ratio <= 85) {
      return (
        isArabic ? 'المصروفات ضمن الحدود' : 'Expenses are within range',
        const Color(0xFFFCD34D),
      );
    }
    return (
      isArabic ? 'نسبة المصروفات مرتفعة' : 'Expense ratio is high',
      const Color(0xFFFDA4AF),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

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

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22.r,
          height: 22.r,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(7.r),
          ),
          child: Icon(icon, size: 11.r, color: color),
        ),
        Gap(8.w),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9.6.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.80),
            ),
          ),
        ),
        Gap(6.w),
        Text(
          value,
          style: TextStyle(
            fontSize: 9.6.sp,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
