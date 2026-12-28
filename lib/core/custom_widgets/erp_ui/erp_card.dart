// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_template/core/theme/app_colors.dart';

/// Base card used by the ERP screens: adaptive card fill, 1px adaptive
/// border, a 14 radius and a soft light-mode shadow. Optionally tappable with
/// an ink ripple.
class ErpCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  final BoxDecoration? decoration;

  const ErpCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.borderColor,
    this.radius = 14,
    this.onTap,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding ?? EdgeInsets.zero, child: child);

    return Container(
      decoration:
          decoration ??
          BoxDecoration(
            color: color ?? AppColor.erpCard(context),
            borderRadius: BorderRadius.circular(radius.r),
            border: Border.all(
              color: borderColor ?? AppColor.erpBorder(context),
              width: 1,
            ),
            boxShadow: AppColor.erpCardShadow(context),
          ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}
