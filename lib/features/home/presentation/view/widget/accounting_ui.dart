import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';

/// Shared visual language for the accounting workspace.
///
/// The dashboard mixes several feature cards; keeping their surfaces, headers,
/// radii and shadows in one place makes the whole screen feel like one product
/// instead of a collection of unrelated modules.
class AccountingCardShell extends StatelessWidget {
  const AccountingCardShell({
    super.key,
    required this.accent,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.padding,
    this.headerBottomGap = 14,
    this.showHeaderDivider = true,
    this.onTap,
  });

  final Color accent;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double headerBottomGap;
  final bool showHeaderDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);
    final border = AppColor.borderColor(context);

    final content = Padding(
      padding: padding ?? EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AccountingIconTile(accent: accent, icon: icon, size: 38),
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
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                        fontFamily: 'Tajawal',
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (subtitle != null) ...[
                      Gap(2.h),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w500,
                          color: muted,
                          fontFamily: 'Tajawal',
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[Gap(8.w), trailing!],
            ],
          ),
          if (showHeaderDivider) ...[
            Gap(headerBottomGap),
            Container(
              height: 1,
              color: border.withValues(alpha: isDark ? 0.55 : 0.75),
            ),
            Gap(headerBottomGap),
          ] else
            Gap(headerBottomGap),
          child,
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: border.withValues(alpha: isDark ? 0.75 : 0.9),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF0F172A,
            ).withValues(alpha: isDark ? 0.22 : 0.055),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                splashColor: accent.withValues(alpha: 0.08),
                highlightColor: accent.withValues(alpha: 0.04),
                child: content,
              ),
            ),
    );
  }
}

class AccountingIconTile extends StatelessWidget {
  const AccountingIconTile({
    super.key,
    required this.accent,
    required this.icon,
    this.size = 36,
    this.iconSize,
    this.radius,
  });

  final Color accent;
  final IconData icon;
  final double size;
  final double? iconSize;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.20),
            accent.withValues(alpha: 0.07),
          ],
        ),
        borderRadius: BorderRadius.circular(radius ?? (size * 0.32).r),
        border: Border.all(color: accent.withValues(alpha: 0.24)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, size: iconSize?.r ?? (size * 0.5).r, color: accent),
    );
  }
}

class AccountingSectionHeader extends StatelessWidget {
  const AccountingSectionHeader({
    super.key,
    required this.accent,
    required this.title,
    required this.subtitle,
    this.badge,
  });

  final Color accent;
  final String title;
  final String subtitle;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);

    return Row(
      children: [
        Container(
          width: 3.5.w,
          height: 36.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [accent, accent.withValues(alpha: 0.25)],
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
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w800,
                  color: foreground,
                  fontFamily: 'Tajawal',
                  letterSpacing: -0.2,
                ),
              ),
              Gap(1.h),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w500,
                  color: muted,
                  fontFamily: 'Tajawal',
                ),
              ),
            ],
          ),
        ),
        if (badge != null) ...[
          Gap(8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: accent.withValues(alpha: 0.20)),
            ),
            child: Text(
              badge!,
              style: TextStyle(
                fontSize: 9.5.sp,
                fontWeight: FontWeight.w700,
                color: accent,
                fontFamily: 'Tajawal',
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class AccountingGradientButton extends StatelessWidget {
  const AccountingGradientButton({
    super.key,
    required this.label,
    required this.accent,
    this.icon,
    this.onTap,
    this.expand = false,
  });

  final String label;
  final Color accent;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                accent,
                Color.lerp(accent, Colors.black, 0.16) ?? accent,
              ],
            ),
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.26),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15.r, color: Colors.white),
                  Gap(6.w),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AccountingOutlineButton extends StatelessWidget {
  const AccountingOutlineButton({
    super.key,
    required this.label,
    required this.accent,
    this.icon,
    this.onTap,
    this.expand = false,
  });

  final String label;
  final Color accent;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final foreground = AppColor.titleFormFiledColor(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: accent.withValues(alpha: 0.18)),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15.r, color: accent),
                Gap(6.w),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
