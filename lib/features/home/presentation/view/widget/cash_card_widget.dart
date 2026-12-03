import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

import 'accounting_ui.dart';

class CashCardWidget extends StatelessWidget {
  const CashCardWidget({super.key, this.onTap});

  final VoidCallback? onTap;

  static const _accent = Color(0xFF0D9488);

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);

    return FadeInUp(
      delay: const Duration(milliseconds: 200),
      duration: const Duration(milliseconds: 350),
      child: AccountingCardShell(
        accent: _accent,
        icon: Icons.account_balance_wallet_rounded,
        title: AppLocaleKey.cashCard.tr(),
        subtitle: AppLocaleKey.cashDesc.tr(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _accent.withValues(alpha: 0.10),
                    _accent.withValues(alpha: 0.03),
                  ],
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                ),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: _accent.withValues(alpha: 0.16)),
              ),
              child: Row(
                children: [
                  AccountingIconTile(
                    accent: _accent,
                    icon: Icons.payments_rounded,
                    size: 42,
                  ),
                  Gap(12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic ? 'رصيد النقدية' : 'Cash on hand',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: muted,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                        Gap(2.h),
                        Text(
                          '—',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w900,
                            color: foreground,
                            fontFamily: 'Tajawal',
                            height: 1,
                          ),
                        ),
                        Gap(4.h),
                        Text(
                          isArabic
                              ? 'اربط حساب النقدية لعرض الرصيد اليومي.'
                              : 'Link a cash account to track daily balances.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w500,
                            color: muted,
                            fontFamily: 'Tajawal',
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Gap(12.h),
            Row(
              children: [
                Expanded(
                  child: _cashChip(
                    context,
                    icon: Icons.menu_book_rounded,
                    label: isArabic ? 'يومية النقدية' : 'Cash journal',
                  ),
                ),
                Gap(8.w),
                Expanded(
                  child: _cashChip(
                    context,
                    icon: Icons.savings_rounded,
                    label: isArabic ? 'النثريات' : 'Petty cash',
                  ),
                ),
              ],
            ),
            if (onTap != null) ...[
              Gap(12.h),
              AccountingGradientButton(
                label: isArabic ? 'إعداد حساب النقدية' : 'Set up cash account',
                accent: _accent,
                icon: Icons.add_rounded,
                expand: true,
                onTap: onTap,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cashChip(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColor.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColor.borderColor(context)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14.r, color: _accent),
          Gap(6.w),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColor.titleFormFiledColor(context),
                fontFamily: 'Tajawal',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
