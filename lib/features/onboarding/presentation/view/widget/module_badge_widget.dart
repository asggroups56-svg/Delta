import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';

class ModuleBadgeWidget extends StatelessWidget {
  const ModuleBadgeWidget({
    super.key,
    required this.icon,
    required this.titleKey,
    this.subtitle,
    required this.badgeColor,
    this.containerColor,
  });

  final IconData icon;
  final String titleKey;
  final String? subtitle;
  final Color badgeColor;
  final Color? containerColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tileBg = isDark ? AppColor.darkBackground : const Color(0xFFF8FAFC);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final mutedColor = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: tileBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: containerColor ?? badgeColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: badgeColor.withValues(alpha: isDark ? 0.25 : 0.2),
              ),
            ),
            child: Icon(icon, size: 18.r, color: badgeColor),
          ),
          Gap(9.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  titleKey.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.text12SDark(context).copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                if (subtitle != null) ...[
                  Gap(2.h),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.bodySmall(context).copyWith(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w500,
                      color: mutedColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
