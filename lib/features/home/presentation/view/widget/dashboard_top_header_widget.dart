import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/features/home/presentation/view/widget/actions_section_widget.dart';
import 'ai_chat_bottom_sheet_widget.dart';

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

  @override
  Widget build(BuildContext context) {
    final displayTitle = title ?? AppLocaleKey.dashboardLabel.tr();
    final displaySubtitle = subtitle ?? 'Delta ERP Enterprise';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
              : [Colors.white, const Color(0xFFF8FAFC)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22.r)),
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFF2563EB).withValues(alpha: isDark ? 0.25 : 0.14),
            width: 1.2,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(
              alpha: isDark ? 0.25 : 0.06,
            ),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: showBackIcon
                ? GestureDetector(
                    onTap: onBackTap ?? () => Navigator.pop(context),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            color: AppColor.cardSurfaceColor(context),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColor.borderColor(context),
                            ),
                          ),
                          child: Icon(
                            context.locale.languageCode == 'ar'
                                ? Icons.arrow_forward_ios_rounded
                                : Icons.arrow_back_ios_new_rounded,
                            color: AppColor.titleFormFiledColor(context),
                            size: 14.r,
                          ),
                        ),
                        Gap(10.w),
                        Expanded(
                          child: _buildTitleColumn(
                            context,
                            displayTitle,
                            displaySubtitle,
                          ),
                        ),
                      ],
                    ),
                  )
                : GestureDetector(
                    onTap: onOpenDrawer,
                    child: Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: EdgeInsets.all(2.r),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF1E3A8A),
                                    Color(0xFF2563EB),
                                    Color(0xFF38BDF8),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF2563EB)
                                        .withValues(alpha: 0.28),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 17.r,
                                backgroundColor: const Color(0xFF1E3A8A),
                                child: Text(
                                  'A',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 1.h,
                              right: 1.w,
                              child: Container(
                                width: 9.r,
                                height: 9.r,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColor.buttonTextColor(context),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Gap(10.w),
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

          Gap(6.w),

          // ── Actions Section ───────────────────────────────────────────────
          ActionsSectionWidget(onToggleLanguage: onToggleLanguage, onOpenDrawer: onOpenDrawer),
        ],
      ),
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
            fontWeight: FontWeight.w900,
            fontSize: 14.5.sp,
            color: AppColor.titleFormFiledColor(context),
            letterSpacing: -0.2,
          ),
        ),
        Row(
          children: [
            Container(
              width: 5.r,
              height: 5.r,
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
            ),
            Gap(5.w),
            Expanded(
              child: Text(
                displaySubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColor.darkTextColor(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

