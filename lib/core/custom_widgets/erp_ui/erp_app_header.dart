// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'erp_icon_badge.dart';
import 'erp_theme_toggle_button.dart';

/// Full-width header bar used by the ERP screens.
///
/// Renders the status-bar safe area, an accent icon badge, optional overline,
/// title, subtitle and trailing action buttons over the active theme's card
/// color with a 1px adaptive bottom border.
class AppHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? overline;
  final List<Widget> actions;
  final Color? accent;
  final double iconBadgeSize;

  const AppHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.overline,
    this.actions = const [],
    this.accent,
    this.iconBadgeSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final resolvedAccent = accent ?? AppColor.erpPrimary(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, topInset + 12.h, 16.w, 12.h),
      decoration: BoxDecoration(
        color: AppColor.erpCard(context),
        border: Border(
          bottom: BorderSide(color: AppColor.erpBorder(context), width: 1),
        ),
      ),
      child: Row(
        children: [
          IconBadge(
            icon: icon,
            color: resolvedAccent,
            size: iconBadgeSize,
            radius: iconBadgeSize * 0.3,
          ),
          Gap(12.w),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (overline != null) ...[
                  Text(
                    overline!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.erp(
                      context: context,
                      size: 10.5,
                      weight: FontWeight.w700,
                      color: resolvedAccent,
                      height: 1.2,
                    ),
                  ),
                  Gap(1.h),
                ],
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.pageTitle(context),
                ),
                if (subtitle != null) ...[
                  Gap(2.h),
                  Text(
                    subtitle!,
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
              ],
            ),
          ),
          Gap(8.w),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ErpThemeToggleButton(),
              for (final action in actions) ...[Gap(8.w), action],
            ],
          ),
        ],
      ),
    );
  }
}
