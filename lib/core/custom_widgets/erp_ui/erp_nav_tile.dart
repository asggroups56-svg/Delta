// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'erp_icon_badge.dart';

/// Unified ERP navigation row: accent icon badge, title, subtitle and a
/// directional chevron (points left in RTL).
class NavTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;
  final bool showChevron;

  const NavTile({
    super.key,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    this.padding,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding:
              padding ?? EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
          child: Row(
            children: [
              IconBadge(icon: icon, color: accent, size: 38, radius: 10),
              Gap(12.w),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.erp(
                        context: context,
                        size: 13,
                        weight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    Gap(2.h),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.erp(
                        context: context,
                        size: 11,
                        weight: FontWeight.w500,
                        color: AppColor.erpTextMuted(context),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Gap(8.w),
              if (trailing != null)
                trailing!
              else if (showChevron)
                Icon(
                  isRtl
                      ? Icons.arrow_back_ios_new_rounded
                      : Icons.arrow_forward_ios_rounded,
                  size: 13.r,
                  color: AppColor.erpTextMuted(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
