import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';

/// Shared ERP modal bottom sheet shell matching the Chart of Accounts filter
/// sheet design across both dark and light themes.
class ErpBottomSheetShell extends StatelessWidget {
  final IconData icon;
  final Color? accent;
  final String title;
  final String? subtitle;
  final VoidCallback? onReset;
  final VoidCallback? onClose;
  final String resetTooltip;
  final String closeTooltip;
  final Widget child;
  final Widget? footer;
  final double maxHeightFactor;

  const ErpBottomSheetShell({
    super.key,
    required this.icon,
    this.accent,
    required this.title,
    this.subtitle,
    this.onReset,
    this.onClose,
    this.resetTooltip = 'Reset',
    this.closeTooltip = 'Close',
    required this.child,
    this.footer,
    this.maxHeightFactor = 0.92,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark
        ? AppColor.darkBackground
        : AppColor.scaffoldColor(context);
    final cardBg = isDark ? AppColor.darkSurface : AppColor.cardColor(context);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final muted = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);
    final resolvedAccent =
        accent ?? (isDark ? AppColor.darkPrimary : AppColor.primaryColor(context));

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
      ),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border(top: BorderSide(color: border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Gap(10.h),
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: muted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              Gap(12.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Container(
                      width: 42.r,
                      height: 42.r,
                      decoration: BoxDecoration(
                        color: resolvedAccent.withValues(alpha: isDark ? 0.16 : 0.12),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: resolvedAccent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Icon(icon, color: resolvedAccent, size: 20.r),
                    ),
                    Gap(11.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (subtitle != null) ...[
                            Gap(2.h),
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: muted,
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (onReset != null) ...[
                      Gap(8.w),
                      ErpSheetIconButton(
                        icon: Icons.refresh_rounded,
                        tooltip: resetTooltip,
                        backgroundColor: cardBg,
                        borderColor: border,
                        iconColor: titleColor,
                        onTap: onReset!,
                      ),
                    ],
                    Gap(8.w),
                    ErpSheetIconButton(
                      icon: Icons.close_rounded,
                      tooltip: closeTooltip,
                      backgroundColor: cardBg,
                      borderColor: border,
                      iconColor: titleColor,
                      onTap: onClose ?? () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Gap(14.h),
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                  child: child,
                ),
              ),
              if (footer != null)
                Container(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 14.h),
                  decoration: BoxDecoration(
                    color: sheetBg,
                    border: Border(top: BorderSide(color: border, width: 1)),
                  ),
                  child: footer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Square bordered icon button used in ERP bottom sheet headers.
class ErpSheetIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final VoidCallback onTap;

  const ErpSheetIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11.r),
        child: Container(
          width: 38.r,
          height: 38.r,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(11.r),
            border: Border.all(color: borderColor),
          ),
          child: Icon(icon, size: 19.r, color: iconColor),
        ),
      ),
    );
  }
}

/// Grouped card with colored vertical accent bar and optional trailing badge.
class ErpSheetSectionCard extends StatelessWidget {
  final Color accent;
  final String title;
  final String? badgeText;
  final List<Widget> children;

  const ErpSheetSectionCard({
    super.key,
    required this.accent,
    required this.title,
    this.badgeText,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.cardColor(context);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 3.5.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              Gap(8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (badgeText != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: accent.withValues(alpha: 0.28)),
                  ),
                  child: Text(
                    badgeText!,
                    style: TextStyle(
                      color: accent,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          Gap(12.h),
          ...children,
        ],
      ),
    );
  }
}
