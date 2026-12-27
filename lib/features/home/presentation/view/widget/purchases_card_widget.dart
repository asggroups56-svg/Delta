import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/features/reports/presentation/view/screen/tax_invoice_webview_screen.dart';

import 'accounting_ui.dart';
import 'upload_invoice_bottom_sheet_widget.dart';
import 'vendor_bill_bottom_sheet_widget.dart';

class PurchasesCardWidget extends StatelessWidget {
  const PurchasesCardWidget({super.key});

  static const _accent = Color(0xFF0284C7);

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return FadeInUp(
      delay: const Duration(milliseconds: 100),
      duration: const Duration(milliseconds: 350),
      child: AccountingCardShell(
        accent: _accent,
        icon: Icons.shopping_bag_rounded,
        title: AppLocaleKey.purchasesCard.tr(),
        subtitle: AppLocaleKey.purchasesDesc.tr(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _purchaseAction(
                      context,
                      accent: const Color(0xFF7C3AED),
                      icon: Icons.qr_code_2_rounded,
                      title: isArabic ? 'الفاتورة الضريبية' : 'Tax Invoice',
                      subtitle: isArabic
                          ? 'إصدار وعرض الفواتير الضريبية'
                          : 'Issue & view tax invoices',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TaxInvoiceWebViewScreen(),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Center(
                      child: Container(
                        width: 28.r,
                        height: 28.r,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColor.cardSurfaceColor(context),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColor.borderColor(context),
                          ),
                        ),
                        child: Text(
                          AppLocaleKey.orLabel.tr(),
                          style: TextStyle(
                            fontSize: 8.5.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColor.darkTextColor(context),
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _purchaseAction(
                      context,
                      accent: const Color(0xFFD97706),
                      icon: Icons.folder_zip_rounded,
                      title: AppLocaleKey.uploadBtn.tr(),
                      subtitle: isArabic
                          ? 'ارفع فاتورة PDF أو صورة'
                          : 'Upload a PDF or image',
                      onTap: () => UploadInvoiceBottomSheetWidget.show(context),
                    ),
                  ),
                ],
              ),
            ),
            Gap(14.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: _accent.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: _accent.withValues(alpha: 0.14)),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 13.r, color: _accent),
                  Gap(7.w),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'التقاط ذكي للفواتير مع مراجعة بشرية قبل الترحيل'
                          : 'AI invoice capture with human review before posting',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColor.darkTextColor(context),
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _purchaseAction(
    BuildContext context, {
    required Color accent,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final foreground = AppColor.titleFormFiledColor(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        splashColor: accent.withValues(alpha: 0.08),
        highlightColor: accent.withValues(alpha: 0.04),
        child: Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.055),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: accent.withValues(alpha: 0.16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AccountingIconTile(accent: accent, icon: icon, size: 34),
                  Gap(10.h),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w800,
                      color: foreground,
                      fontFamily: 'Tajawal',
                      height: 1.25,
                    ),
                  ),
                  Gap(3.h),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColor.darkTextColor(context),
                      fontFamily: 'Tajawal',
                      height: 1.35,
                    ),
                  ),
                ],
              ),
              Gap(10.h),
              Row(
                children: [
                  Text(
                    AppLocaleKey.newBtn.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w800,
                      color: accent,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                  Gap(4.w),
                  Icon(Icons.arrow_forward_rounded, size: 12.r, color: accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
