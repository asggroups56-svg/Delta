import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/features/onboarding/data/model/on_boarding_type.dart';
import 'package:my_template/features/onboarding/presentation/view/widget/all_in_one_illustration_widget.dart';
import 'package:my_template/features/onboarding/presentation/view/widget/analytics_illustration_widget.dart';
import 'package:my_template/features/onboarding/presentation/view/widget/automation_illustration_widget.dart';

class PageSlideWidget extends StatelessWidget {
  const PageSlideWidget({
    super.key,
    required this.item,
    this.isCompact = false,
  });

  final OnboardingItemModel item;

  /// Side-by-side layout used on short, wide screens (phone landscape).
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTitle(context, fontSize: 19.sp),
                  Gap(8.h),
                  _buildSubtitle(context, fontSize: 12.sp),
                ],
              ),
            ),
            Gap(20.w),
            Expanded(
              flex: 5,
              child: _buildPreviewPanel(context, scaleDown: true),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: _buildPreviewPanel(context),
            ),
          ),
          Gap(28.h),
          _buildTitle(context, fontSize: 25.sp),
          Gap(10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: _buildSubtitle(context, fontSize: 13.5.sp),
          ),
          Gap(24.h),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context, {required double fontSize}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FadeInUp(
      key: ValueKey('title_${item.type}'),
      duration: const Duration(milliseconds: 400),
      child: Text(
        item.titleKey.tr(),
        textAlign: TextAlign.center,
        style: AppTextStyle.bodyMedium(context).copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          height: 1.3,
          color: isDark
              ? AppColor.darkTextPrimary
              : AppColor.titleFormFiledColor(context),
        ),
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context, {required double fontSize}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FadeInUp(
      key: ValueKey('subtitle_${item.type}'),
      duration: const Duration(milliseconds: 500),
      child: Text(
        item.subtitleKey.tr(),
        textAlign: TextAlign.center,
        style: AppTextStyle.bodyMedium(context).copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w400,
          color: isDark
              ? AppColor.darkTextSecondary
              : AppColor.darkTextColor(context),
          height: 1.65,
        ),
      ),
    );
  }

  Widget _buildPreviewPanel(BuildContext context, {bool scaleDown = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.cardColor(context);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(18.r),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: border, width: 1),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: scaleDown
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: _buildGraphicIllustration(item),
              )
            : _buildGraphicIllustration(item),
      ),
    );
  }

  Widget _buildGraphicIllustration(OnboardingItemModel item) {
    switch (item.type) {
      case OnboardingType.allInOne:
        return AllinOneillustrationWidget(color: item.accentColor);
      case OnboardingType.analytics:
        return AnalyticsIllustrationWidget(color: item.accentColor);
      case OnboardingType.automation:
        return AutomationIllustrationWidget(color: item.accentColor);
    }
  }
}
