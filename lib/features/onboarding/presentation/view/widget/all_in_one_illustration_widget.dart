import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/images/app_images.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/onboarding/presentation/view/widget/module_badge_widget.dart';

class AllinOneillustrationWidget extends StatelessWidget {
  const AllinOneillustrationWidget({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = context.locale.languageCode == 'ar';
    final primary = isDark ? AppColor.darkPrimary : color;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Gap(8.h),
        ZoomIn(
          duration: const Duration(milliseconds: 600),
          child: Container(
            width: 72.r,
            height: 72.r,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColor.darkPrimaryContainer.withValues(alpha: 0.45)
                  : primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: primary.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(14.r),
              child: Image.asset(
                AppImages.assetsGlobalIconLogo,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        Gap(10.h),
        Text(
          'DELTA CORE',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: primary,
          ),
        ),
        Gap(22.h),
        Row(
          children: [
            Expanded(
              child: FadeInUp(
                duration: const Duration(milliseconds: 450),
                child: ModuleBadgeWidget(
                  icon: Icons.point_of_sale_rounded,
                  titleKey: 'sales',
                  subtitle: isAr ? 'فواتير وتحصيل' : 'Invoices & Billing',
                  badgeColor: const Color(0xFFA78BFA),
                  containerColor: isDark
                      ? AppColor.darkPurpleContainer
                      : const Color(0xFFA78BFA).withValues(alpha: 0.14),
                ),
              ),
            ),
            Gap(10.w),
            Expanded(
              child: FadeInUp(
                duration: const Duration(milliseconds: 520),
                child: ModuleBadgeWidget(
                  icon: Icons.inventory_2_outlined,
                  titleKey: 'inventory',
                  subtitle: isAr ? 'مستودعات وجرد' : 'Warehouses & Stock',
                  badgeColor: const Color(0xFFFBBF24),
                  containerColor: isDark
                      ? AppColor.darkWarningContainer
                      : const Color(0xFFFBBF24).withValues(alpha: 0.16),
                ),
              ),
            ),
          ],
        ),
        Gap(10.h),
        Row(
          children: [
            Expanded(
              child: FadeInUp(
                duration: const Duration(milliseconds: 590),
                child: ModuleBadgeWidget(
                  icon: Icons.account_balance_rounded,
                  titleKey: 'accounting',
                  subtitle: isAr ? 'قيود وتقارير' : 'Journals & Reports',
                  badgeColor: const Color(0xFF34D399),
                  containerColor: isDark
                      ? AppColor.darkSuccessContainer
                      : const Color(0xFF34D399).withValues(alpha: 0.14),
                ),
              ),
            ),
            Gap(10.w),
            Expanded(
              child: FadeInUp(
                duration: const Duration(milliseconds: 660),
                child: ModuleBadgeWidget(
                  icon: Icons.people_alt_outlined,
                  titleKey: 'crm',
                  subtitle: isAr ? 'متابعة وحسابات' : 'Clients & Follow-up',
                  badgeColor: const Color(0xFF38BDF8),
                  containerColor: isDark
                      ? AppColor.darkPrimaryContainer
                      : const Color(0xFF38BDF8).withValues(alpha: 0.14),
                ),
              ),
            ),
          ],
        ),
        Gap(4.h),
      ],
    );
  }
}
