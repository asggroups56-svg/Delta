import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/features/home/presentation/view/widget/ai_chat_bottom_sheet_widget.dart';

class ActionsSectionWidget extends StatelessWidget {
  const ActionsSectionWidget({
    super.key,
    required this.onToggleLanguage,
    required this.onOpenDrawer,
  });

  final VoidCallback onToggleLanguage;
  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1) AI Assistant Pill Button
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (ctx) => const AiChatBottomSheetWidget(),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E40AF), Color(0xFF2563EB)],
              ),
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E40AF).withValues(alpha: 0.25),
                  blurRadius: 6.r,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColor.buttonTextColor(context),
                  size: 13,
                ),
                Gap(4.w),
                Text(
                  'AI',
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColor.buttonTextColor(context),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        Gap(6.w),
    
        // 2) Notification Button
        Stack(
          clipBehavior: Clip.none,
          children: [
            InkWell(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (ctx) => const AiChatBottomSheetWidget(),
                );
              },
              borderRadius: BorderRadius.circular(10.r),
              child: Container(
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(
                  color: AppColor.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: AppColor.darkTextColor(context),
                  size: 18,
                ),
              ),
            ),
            Positioned(
              top: -2.h,
              right: -2.w,
              child: Container(
                width: 14.r,
                height: 14.r,
                decoration: BoxDecoration(
                  color: const Color(0xFFDC2626),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColor.whiteColor(context),
                    width: 1.2,
                  ),
                ),
                child: Center(
                  child: Text(
                    '1',
                    style: TextStyle(
                      fontSize: 8.sp,
                      color: AppColor.whiteColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Gap(6.w),
    
        // 3) Language Switcher Chip
        InkWell(
          onTap: onToggleLanguage,
          borderRadius: BorderRadius.circular(10.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: AppColor.cardSurfaceColor(context),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: AppColor.borderColor(context)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.language_rounded,
                  color: Color(0xFF2563EB),
                  size: 14,
                ),
                Gap(4.w),
                Text(
                  AppLocaleKey.langSwitchShort.tr(),
                  style: TextStyle(
                    color: AppColor.titleFormFiledColor(context),
                    fontWeight: FontWeight.w800,
                    fontSize: 10.5.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
        Gap(6.w),
    
        // 4) Navigation Menu Button
        InkWell(
          onTap: onOpenDrawer,
          borderRadius: BorderRadius.circular(10.r),
          child: Container(
            padding: EdgeInsets.all(6.r),
            decoration: BoxDecoration(
              color: AppColor.cardSurfaceColor(context),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: AppColor.borderColor(context)),
            ),
            child: Icon(
              Icons.menu_rounded,
              color: AppColor.titleFormFiledColor(context),
              size: 18,
            ),
          ),
        ),
      ],
    );
  }
}
