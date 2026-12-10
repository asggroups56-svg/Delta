import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/features/home/presentation/view/widget/actions_section_widget.dart';

class DashboardTopHeaderWidget extends StatelessWidget {
  final VoidCallback onToggleLanguage;
  final VoidCallback onOpenDrawer;
  final String? title;
  final String? subtitle;
  final bool showBackIcon;
  final VoidCallback? onBackTap;

  const DashboardTopHeaderWidget({
    super.key,
    required this.onToggleLanguage,
    required this.onOpenDrawer,
    this.title,
    this.subtitle,
    this.showBackIcon = false,
    this.onBackTap,
  });

  static const Color _ink = Color(0xFF0B1730);
  static const Color _online = Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    final displayTitle = title ?? AppLocaleKey.dashboardLabel.tr();
    final displaySubtitle = subtitle ?? 'Delta ERP Enterprise';

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 6.h),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: showBackIcon
                  ? (onBackTap ?? () => Navigator.pop(context))
                  : onOpenDrawer,
              borderRadius: BorderRadius.circular(16.r),
              child: Row(
                children: [
                  showBackIcon ? _buildBackButton(context) : _buildAvatar(context),
                  Gap(12.w),
                  Expanded(
                    child: _buildTitleColumn(
                      context,
                      displayTitle,
                      displaySubtitle,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Gap(8.w),
          ActionsSectionWidget(
            onToggleLanguage: onToggleLanguage,
            onOpenDrawer: onOpenDrawer,
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return Container(
      width: 42.r,
      height: 42.r,
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColor.borderColor(context).withValues(alpha: 0.8),
        ),
      ),
      child: Icon(
        context.locale.languageCode == 'ar'
            ? Icons.arrow_forward_ios_rounded
            : Icons.arrow_back_ios_new_rounded,
        color: AppColor.titleFormFiledColor(context),
        size: 16.r,
      ),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 42.r,
          height: 42.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _ink,
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Text(
            'A',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        Positioned(
          bottom: -2.r,
          right: -2.r,
          child: Container(
            width: 12.r,
            height: 12.r,
            decoration: BoxDecoration(
              color: _online,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColor.scaffoldColor(context),
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitleColumn(
    BuildContext context,
    String displayTitle,
    String displaySubtitle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          displayTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18.sp,
            color: AppColor.titleFormFiledColor(context),
            letterSpacing: -0.3,
          ),
        ),
        Gap(2.h),
        Text(
          displaySubtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            color: AppColor.darkTextColor(context),
          ),
        ),
      ],
    );
  }
}