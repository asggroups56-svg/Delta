// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'erp_icon_badge.dart';

/// Collapsible card used for report categories and company sections.
///
/// The expanded state is controlled by the parent (`expanded` + `onToggle`)
/// so it can live in a Cubit (search auto-expand) or in local state.
class ExpandableCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String? subtitle;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;
  final EdgeInsetsGeometry? contentPadding;
  final double? trailingGap;

  const ExpandableCard({
    super.key,
    required this.icon,
    required this.accent,
    required this.title,
    this.subtitle,
    required this.expanded,
    required this.onToggle,
    required this.child,
    this.contentPadding,
    this.trailingGap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = expanded
        ? accent.withValues(alpha: 0.42)
        : AppColor.erpBorder(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColor.erpCard(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: AppColor.erpCardShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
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
                              size: 13.5,
                              weight: FontWeight.w800,
                              height: 1.3,
                            ),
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
                    Gap(trailingGap ?? 8.w),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 22.r,
                        color: expanded
                            ? accent
                            : AppColor.erpTextMuted(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ClipRect(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: expanded
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColor.erpBorder(context),
                        ),
                        Padding(
                          padding: contentPadding ?? EdgeInsets.all(14.r),
                          child: child,
                        ),
                      ],
                    )
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ),
        ],
      ),
    );
  }
}
