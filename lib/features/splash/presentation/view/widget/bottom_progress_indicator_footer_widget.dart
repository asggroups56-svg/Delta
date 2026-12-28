import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';

class BottomProgressIndicatorFooterWidget extends StatefulWidget {
  const BottomProgressIndicatorFooterWidget({super.key});

  @override
  State<BottomProgressIndicatorFooterWidget> createState() =>
      _BottomProgressIndicatorFooterWidgetState();
}

class _BottomProgressIndicatorFooterWidgetState
    extends State<BottomProgressIndicatorFooterWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColor.darkPrimary : AppColor.primaryColor(context);
    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : primary.withValues(alpha: 0.14);
    final muted = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 42.h,
      child: FadeIn(
        duration: const Duration(milliseconds: 500),
        delay: const Duration(milliseconds: 350),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final progress = Curves.easeInOutCubic.transform(
                  _controller.value,
                );
                return SizedBox(
                  width: 156.w,
                  height: 3.h,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: trackColor,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: progress.clamp(0.02, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10.r),
                            gradient: LinearGradient(
                              colors: [
                                primary.withValues(alpha: 0.55),
                                primary,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primary.withValues(alpha: 0.5),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            Gap(14.h),
            Text(
              'versionPoweredBy'.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyle.text10SDark(context).copyWith(
                fontSize: 10.5.sp,
                color: muted.withValues(alpha: 0.75),
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
