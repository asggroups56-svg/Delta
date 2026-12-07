import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';

/// Section heading used across the home dashboard.
///
/// The little vertical accent rail, uppercase eyebrow and optional trailing
/// widget give every section the same rhythm without repeating layout code.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.accent,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Color? accent;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final accentColor = accent ?? AppColor.primaryColor(context);
    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 3.5.w,
          height: 44.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [accentColor, accentColor.withValues(alpha: 0.18)],
            ),
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
        Gap(10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                  letterSpacing: 0.9,
                  height: 1.1,
                ),
              ),
              Gap(3.h),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.5.sp,
                  fontWeight: FontWeight.w900,
                  color: foreground,
                  letterSpacing: -0.3,
                  height: 1.15,
                ),
              ),
              if (subtitle != null) ...[
                Gap(3.h),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w500,
                    color: muted,
                    height: 1.35,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[Gap(8.w), trailing!],
      ],
    );
  }
}
