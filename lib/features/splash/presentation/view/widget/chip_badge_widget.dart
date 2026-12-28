import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';

class ChipBadgeWidget extends StatelessWidget {
  const ChipBadgeWidget({
    super.key,
    required this.icon,
    required this.label,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.cardColor(context);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final labelColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final resolvedIconColor =
        iconColor ?? (isDark ? AppColor.darkPrimary : AppColor.primaryColor(context));

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15.r, color: resolvedIconColor),
          Gap(6.w),
          Text(
            label,
            style: AppTextStyle.bodySmall(context).copyWith(
              fontSize: 12.sp,
              color: labelColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
