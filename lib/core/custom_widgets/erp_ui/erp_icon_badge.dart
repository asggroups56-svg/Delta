// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_template/core/theme/app_colors.dart';

/// Rounded tinted icon container used across the ERP screens.
///
/// The accent color fills the badge at low opacity with a subtle matching
/// border, while the icon itself is rendered in the bright accent color.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double size;
  final double radius;
  final double? iconSize;

  const IconBadge({
    super.key,
    required this.icon,
    this.color,
    this.size = 38,
    this.radius = 10,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedIconSize = iconSize ?? size * 0.52;
    final resolvedColor = color ?? AppColor.erpPrimary(context);

    return Container(
      width: size.r,
      height: size.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: resolvedColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(radius.r),
        border: Border.all(
          color: resolvedColor.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: Icon(icon, color: resolvedColor, size: resolvedIconSize.r),
    );
  }
}
