// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';

/// Compact KPI card used in the three-column stats row of the profile screen.
class CompanyStatCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String value;
  final String subValue;
  final String label;

  const CompanyStatCard({
    super.key,
    required this.icon,
    required this.accent,
    required this.value,
    required this.subValue,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return ErpCard(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 11.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: accent.withValues(alpha: 0.28), width: 1),
        color: AppColor.erpCard(context),
        boxShadow: AppColor.erpCardShadow(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconBadge(icon: icon, color: accent, size: 30, radius: 15),
          Gap(7.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyle.erp(
              context: context,
              size: 12.5,
              weight: FontWeight.w800,
              tabularNumbers: true,
              height: 1.2,
            ),
          ),
          Gap(2.h),
          Text(
            subValue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyle.erp(
              context: context,
              size: 8.8,
              weight: FontWeight.w700,
              tabularNumbers: true,
              color: accent,
              height: 1.25,
            ),
          ),
          Gap(2.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyle.erp(
              context: context,
              size: 9,
              weight: FontWeight.w500,
              color: AppColor.erpTextMuted(context),
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
