import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/app_colors.dart';

/// Shared card chrome for the three accounting trees.
///
/// Keeping the surface, radius, border and the header layout in one place makes
/// the chart of accounts, assistant codes and cost centers read as one family
/// instead of three unrelated cards.
class TreeSectionCard extends StatelessWidget {
  const TreeSectionCard({
    super.key,
    required this.accent,
    required this.isOpen,
    required this.header,
    required this.body,
    this.onLayoutEnd,
    this.footer,
    this.embedded = false,
  });

  final Color accent;
  final bool isOpen;
  final Widget header;
  final Widget body;
  final VoidCallback? onLayoutEnd;
  final Widget? footer;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = AppColor.borderColor(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: embedded
          ? null
          : BoxDecoration(
              color: AppColor.cardColor(context),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: isOpen
                    ? accent.withValues(alpha: isDark ? 0.46 : 0.30)
                    : border.withValues(alpha: isDark ? 0.75 : 0.9),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(
                    0xFF0F172A,
                  ).withValues(alpha: isDark ? 0.20 : 0.045),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
      clipBehavior: embedded ? Clip.none : Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            onEnd: onLayoutEnd,
            child: !isOpen
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 1,
                        color: accent.withValues(alpha: 0.14),
                      ),
                      body,
                    ],
                  ),
          ),
          ?footer,
        ],
      ),
    );
  }
}

/// Header used by every accounting tree card.
///
/// The whole row toggles the card; the branch/refresh buttons keep their own
/// hit areas so tapping them never collapses the section by accident.
class TreeSectionHeader extends StatelessWidget {
  const TreeSectionHeader({
    super.key,
    required this.accent,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isOpen,
    required this.onToggle,
    this.onToggleBranches,
    this.branchesExpanded = false,
    this.onRefresh,
    this.busy = false,
  });

  final Color accent;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isOpen;
  final VoidCallback onToggle;
  final VoidCallback? onToggleBranches;
  final bool branchesExpanded;
  final VoidCallback? onRefresh;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onToggle,
        splashColor: accent.withValues(alpha: 0.06),
        highlightColor: accent.withValues(alpha: 0.03),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(13.w, 12.h, 11.w, 12.h),
          child: Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withValues(alpha: isDark ? 0.24 : 0.16),
                      accent.withValues(alpha: isDark ? 0.09 : 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: accent.withValues(alpha: isDark ? 0.34 : 0.22),
                  ),
                ),
                child: Icon(icon, size: 20.r, color: accent),
              ),
              Gap(11.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                        fontFamily: 'Tajawal',
                        letterSpacing: -0.2,
                        height: 1.15,
                      ),
                    ),
                    Gap(3.h),
                    Row(
                      children: [
                        Container(
                          width: 5.r,
                          height: 5.r,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.75),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Gap(5.w),
                        Expanded(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w600,
                              color: muted,
                              fontFamily: 'Tajawal',
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Gap(6.w),
              _HeaderIconButton(
                icon: branchesExpanded
                    ? Icons.unfold_less_rounded
                    : Icons.unfold_more_rounded,
                tooltip: branchesExpanded
                    ? _tr(context, 'طي الفروع', 'Collapse branches')
                    : _tr(context, 'توسيع الفروع', 'Expand branches'),
                onTap: onToggleBranches,
                accent: accent,
              ),
              Gap(5.w),
              _HeaderIconButton(
                icon: Icons.refresh_rounded,
                tooltip: _tr(context, 'تحديث', 'Refresh'),
                onTap: busy ? null : onRefresh,
                accent: accent,
                spinning: busy,
              ),
              Gap(7.w),
              Tooltip(
                message: isOpen
                    ? _tr(context, 'لم الشجرة', 'Collapse tree')
                    : _tr(context, 'فتح الشجرة', 'Expand tree'),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 34.r,
                  height: 34.r,
                  decoration: BoxDecoration(
                    color: isOpen
                        ? accent.withValues(alpha: 0.12)
                        : AppColor.cardSurfaceColor(context),
                    borderRadius: BorderRadius.circular(11.r),
                    border: Border.all(
                      color: isOpen
                          ? accent.withValues(alpha: 0.26)
                          : AppColor.borderColor(context),
                    ),
                  ),
                  child: AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 21.r,
                      color: isOpen ? accent : muted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _tr(BuildContext context, String ar, String en) =>
      context.locale.languageCode == 'ar' ? ar : en;
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.accent,
    this.spinning = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color accent;
  final bool spinning;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final muted = AppColor.darkTextColor(context);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10.r),
          child: Container(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              color: AppColor.cardSurfaceColor(context),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: AppColor.borderColor(context).withValues(alpha: 0.9),
              ),
            ),
            child: spinning
                ? Padding(
                    padding: EdgeInsets.all(8.r),
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: accent.withValues(alpha: 0.8),
                    ),
                  )
                : Icon(
                    icon,
                    size: 17.r,
                    color: enabled
                        ? accent.withValues(alpha: 0.9)
                        : muted.withValues(alpha: 0.35),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Compact square search field shared by the tree bodies.
class TreeSearchField extends StatelessWidget {
  const TreeSearchField({
    super.key,
    required this.controller,
    required this.accent,
    required this.hintText,
    required this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.showClear = false,
  });

  final TextEditingController controller;
  final Color accent;
  final String hintText;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final bool showClear;

  @override
  Widget build(BuildContext context) {
    final foreground = AppColor.titleFormFiledColor(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColor.textFormFillColor(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: accent.withValues(alpha: 0.20)),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: TextStyle(
          fontSize: 12.5.sp,
          color: foreground,
          fontFamily: 'Tajawal',
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            fontSize: 11.5.sp,
            color: AppColor.darkTextColor(context).withValues(alpha: 0.55),
            fontFamily: 'Tajawal',
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 11.h),
          prefixIcon: Icon(Icons.search_rounded, size: 19.r, color: accent),
          suffixIcon: showClear
              ? IconButton(
                  icon: Icon(Icons.close_rounded, size: 18.r),
                  color: AppColor.darkTextColor(context),
                  splashRadius: 18.r,
                  onPressed: onClear,
                )
              : null,
        ),
      ),
    );
  }
}
