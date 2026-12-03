import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

import 'accounting_ui.dart';

class TaxReturnsCardWidget extends StatelessWidget {
  const TaxReturnsCardWidget({super.key, this.onTap});

  final void Function()? onTap;

  static const _accent = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final steps = [
      AppLocaleKey.taxReturnStep1.tr(),
      AppLocaleKey.taxReturnStep2.tr(),
      AppLocaleKey.taxReturnStep3.tr(),
    ];
    final stepDescriptions = isArabic
        ? const [
            'بيانات المنشأة والملف الضريبي',
            'تحديد فترة الإقرار الضريبي',
            'ربط الحسابات بالبنود الضريبية',
          ]
        : const [
            'Company details and tax profile',
            'Set the VAT filing period',
            'Map accounts to tax lines',
          ];

    return FadeInUp(
      delay: const Duration(milliseconds: 300),
      duration: const Duration(milliseconds: 350),
      child: AccountingCardShell(
        accent: _accent,
        icon: Icons.assignment_turned_in_rounded,
        title: AppLocaleKey.taxReturnsCard.tr(),
        subtitle: isArabic
            ? 'ثلاث خطوات للبقاء متوافقاً مع المتطلبات الضريبية'
            : 'Three steps to stay compliant with tax requirements',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < steps.length; i++)
              _buildStep(
                context,
                index: i,
                label: steps[i],
                description: stepDescriptions[i],
                isLast: i == steps.length - 1,
              ),
            Gap(14.h),
            AccountingGradientButton(
              label: AppLocaleKey.viewTaxReturns.tr(),
              accent: _accent,
              icon: Icons.arrow_forward_rounded,
              expand: true,
              onTap: onTap,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(
    BuildContext context, {
    required int index,
    required String label,
    required String description,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26.r,
            child: Column(
              children: [
                Container(
                  width: 26.r,
                  height: 26.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                    border: Border.all(color: _accent.withValues(alpha: 0.26)),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w900,
                      color: _accent,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: _accent.withValues(alpha: 0.16),
                    ),
                  ),
              ],
            ),
          ),
          Gap(10.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4.h, bottom: isLast ? 0 : 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColor.titleFormFiledColor(context),
                      fontFamily: 'Tajawal',
                      height: 1.4,
                    ),
                  ),
                  Gap(1.h),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColor.darkTextColor(context),
                      fontFamily: 'Tajawal',
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
