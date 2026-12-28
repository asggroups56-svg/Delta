// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';

/// Label/value row used inside the expanded company profile sections.
class CompanyDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const CompanyDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: 7.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: AppTextStyle.erp(
                context: context,
                size: 11,
                weight: FontWeight.w500,
                color: AppColor.erpTextMuted(context),
                height: 1.35,
              ),
            ),
          ),
          Gap(12.w),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTextStyle.erp(
                context: context,
                size: 11.5,
                weight: FontWeight.w700,
                tabularNumbers: true,
                color: AppColor.erpTextPrimary(context),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );

    if (!showDivider) return row;
    return Column(
      children: [
        row,
        Divider(
          height: 1,
          thickness: 1,
          color: AppColor.erpBorderSoft(context),
        ),
      ],
    );
  }
}
