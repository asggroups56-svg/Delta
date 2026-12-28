import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/features/onboarding/presentation/view/widget/chart_bar_widget.dart';

class AnalyticsIllustrationWidget extends StatelessWidget {
  const AnalyticsIllustrationWidget({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final green = isDark ? AppColor.darkSuccess : const Color(0xFF059669);
    final greenContainer = isDark
        ? AppColor.darkSuccessContainer.withValues(alpha: 0.65)
        : const Color(0xFF10B981).withValues(alpha: 0.12);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final mutedColor = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final insetBg = isDark ? AppColor.darkBackground : const Color(0xFFF8FAFC);

    return FadeIn(
      duration: const Duration(milliseconds: 500),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(
                  color: greenContainer,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: green.withValues(alpha: 0.25)),
                ),
                child: Icon(Icons.analytics_rounded, size: 22.r, color: green),
              ),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'weeklySales'.tr(),
                      style: AppTextStyle.bodyMedium(context).copyWith(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    Gap(2.h),
                    Text(
                      'updatedNow'.tr(),
                      style: AppTextStyle.bodySmall(context).copyWith(
                        fontSize: 11.sp,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: greenContainer,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_up_rounded, size: 14.r, color: green),
                    Gap(4.w),
                    Text(
                      '+28%',
                      style: AppTextStyle.bodySmall(context).copyWith(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w800,
                        color: green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gap(28.h),

          // Bar Chart
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ChartBarWidget(
                height: 44.h,
                color: isDark
                    ? const Color(0xFF134E4A)
                    : green.withValues(alpha: 0.35),
              ),
              ChartBarWidget(
                height: 86.h,
                color: isDark
                    ? const Color(0xFF1B6B56)
                    : green.withValues(alpha: 0.6),
              ),
              ChartBarWidget(
                height: 54.h,
                color: isDark
                    ? const Color(0xFF165B4A)
                    : green.withValues(alpha: 0.45),
              ),
              ChartBarWidget(height: 122.h, color: green),
              ChartBarWidget(
                height: 70.h,
                color: isDark
                    ? const Color(0xFF1B6B56)
                    : green.withValues(alpha: 0.65),
              ),
            ],
          ),
          Gap(20.h),
          Divider(height: 1, color: border),
          Gap(16.h),

          // Metrics Summary Box
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
            decoration: BoxDecoration(
              color: insetBg,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${'totalProfit'.tr()}:',
                  style: AppTextStyle.bodySmall(context).copyWith(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
                Text(
                  '\$48,920.00',
                  style: AppTextStyle.bodySmall(context).copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w900,
                    color: green,
                    letterSpacing: 0.4,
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
