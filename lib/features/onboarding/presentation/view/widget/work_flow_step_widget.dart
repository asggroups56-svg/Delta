import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';

class WorkFlowStepWidget extends StatelessWidget {
  const WorkFlowStepWidget({
    super.key,
    required this.icon,
    required this.titleKey,
    required this.statusKey,
    required this.stepColor,
    this.containerColor,
    required this.isCompleted,
  });

  final IconData icon;
  final String titleKey;
  final String statusKey;
  final Color stepColor;
  final Color? containerColor;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tileBg = isDark ? AppColor.darkBackground : const Color(0xFFF8FAFC);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final checkColor = isDark ? AppColor.darkSuccess : const Color(0xFF059669);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: tileBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: containerColor ?? stepColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11.r),
              border: Border.all(
                color: stepColor.withValues(alpha: isDark ? 0.3 : 0.2),
              ),
            ),
            child: Icon(icon, size: 20.r, color: stepColor),
          ),
          Gap(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleKey.tr(),
                  style: AppTextStyle.text12SDark(context).copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                Gap(3.h),
                Text(
                  statusKey.tr(),
                  style: AppTextStyle.text10SDark(context).copyWith(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: stepColor,
                  ),
                ),
              ],
            ),
          ),
          Gap(8.w),
          Icon(
            Icons.check_circle_outline_rounded,
            size: 20.r,
            color: checkColor,
          ),
        ],
      ),
    );
  }
}
