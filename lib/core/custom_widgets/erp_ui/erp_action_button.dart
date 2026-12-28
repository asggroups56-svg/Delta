// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';

/// Header action button used across the ERP screens.
///
/// [filled] renders the primary CTA (export) with the adaptive primary fill;
/// otherwise an outlined square button with a primary-tinted icon.
class ErpActionButton extends StatelessWidget {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;
  final bool filled;
  final Color? color;
  final String? tooltip;
  final double height;
  final bool loading;

  const ErpActionButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
    this.filled = false,
    this.color,
    this.tooltip,
    this.height = 40,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColor.erpPrimary(context);
    final foreground = filled ? AppColor.erpOnPrimary(context) : accent;
    final background = filled ? accent : AppColor.erpSurface(context);
    final border = filled ? accent : AppColor.erpBorder(context);

    final button = Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height.r,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: label == null ? 0 : 14.w),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  SizedBox(
                    width: 16.r,
                    height: 16.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: foreground,
                    ),
                  )
                else
                  Icon(icon, size: 18.r, color: foreground),
                if (label != null) ...[
                  Gap(6.w),
                  Text(
                    label!,
                    maxLines: 1,
                    style: AppTextStyle.erp(
                      context: context,
                      size: 12,
                      weight: FontWeight.w700,
                      color: foreground,
                      height: 1.1,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    final sized = label == null
        ? SizedBox(width: height.r, height: height.r, child: button)
        : button;

    if (tooltip == null) return sized;
    return Tooltip(message: tooltip!, child: sized);
  }
}

/// Small rounded count badge used next to card titles (e.g. bank accounts).
class CountPill extends StatelessWidget {
  final String value;
  final Color? color;

  const CountPill({super.key, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? AppColor.erpGreen(context);
    return Container(
      constraints: BoxConstraints(minWidth: 26.r),
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: resolved.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: resolved.withValues(alpha: 0.28), width: 1),
      ),
      child: Text(
        value,
        style: AppTextStyle.erp(
          context: context,
          size: 11,
          weight: FontWeight.w800,
          tabularNumbers: true,
          color: resolved,
          height: 1.1,
        ),
      ),
    );
  }
}
