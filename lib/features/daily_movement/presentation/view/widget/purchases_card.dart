// ignore: deprecated_member_use
import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

/// Purchases core-module card: AI description, tax invoice tile, upload tile
/// joined by an "or" divider and the smart-capture info banner.
class PurchasesCard extends StatelessWidget {
  final VoidCallback onTaxInvoiceTap;
  final VoidCallback onUploadTap;

  const PurchasesCard({
    super.key,
    required this.onTaxInvoiceTap,
    required this.onUploadTap,
  });

  @override
  Widget build(BuildContext context) {
    return ErpCard(
      padding: EdgeInsets.all(14.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(
                icon: Icons.shopping_bag_rounded,
                color: AppColor.erpPrimary(context),
                size: 40,
                radius: 12,
              ),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocaleKey.purchasesCard.tr(),
                      style: AppTextStyle.erp(
                        context: context,
                        size: 15.5,
                        weight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    Gap(3.h),
                    Text(
                      AppLocaleKey.erpPurchasesDescription.tr(),
                      style: AppTextStyle.erp(
                        context: context,
                        size: 10.8,
                        weight: FontWeight.w500,
                        color: AppColor.erpTextMuted(context),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gap(12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _ModuleChoiceTile(
                  icon: Icons.qr_code_2_rounded,
                  accent: AppColor.erpPurple(context),
                  title: AppLocaleKey.erpTaxInvoice.tr(),
                  description: AppLocaleKey.erpTaxInvoiceDesc.tr(),
                  onTap: onTaxInvoiceTap,
                ),
              ),
              _OrDivider(label: AppLocaleKey.orLabel.tr()),
              Expanded(
                child: _ModuleChoiceTile(
                  icon: Icons.upload_file_rounded,
                  accent: AppColor.erpAmber(context),
                  title: AppLocaleKey.erpUploadInvoice.tr(),
                  description: AppLocaleKey.erpUploadInvoiceDesc.tr(),
                  onTap: onUploadTap,
                ),
              ),
            ],
          ),
          Gap(12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: AppColor.erpPrimary(context).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: AppColor.erpPrimary(context).withValues(alpha: 0.22),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 15.r,
                  color: AppColor.erpPrimary(context),
                ),
                Gap(8.w),
                Expanded(
                  child: Text(
                    AppLocaleKey.erpInvoiceAiBanner.tr(),
                    style: AppTextStyle.erp(
                      context: context,
                      size: 10.5,
                      weight: FontWeight.w500,
                      color: AppColor.erpPrimary(context),
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PreliminaryInvoiceCard extends StatelessWidget {
  final VoidCallback onTap;

  const PreliminaryInvoiceCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = AppColor.erpPrimary(context);

    return Material(
      color: accent.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: accent.withValues(alpha: 0.28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: accent.withValues(alpha: 0.1),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 10.h),
          child: Row(
            children: [
              IconBadge(
                icon: Icons.pending_actions_rounded,
                color: accent,
                size: 36,
                radius: 10,
              ),
              Gap(10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocaleKey.erpPreliminaryInvoiceApproval.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.erp(
                        context: context,
                        size: 12.5,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Gap(2.h),
                    Text(
                      AppLocaleKey.erpPreliminaryInvoiceApprovalDesc.tr(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.erp(
                        context: context,
                        size: 10,
                        weight: FontWeight.w500,
                        color: AppColor.erpTextMuted(context),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Gap(8.w),
              Icon(Icons.arrow_back_ios_new_rounded, size: 15.r, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleChoiceTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ModuleChoiceTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: accent.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: accent.withValues(alpha: 0.28), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: accent.withValues(alpha: 0.10),
        child: Padding(
          padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(icon: icon, color: accent, size: 34, radius: 10),
              Gap(8.h),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.erp(
                  context: context,
                  size: 12.5,
                  weight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              Gap(2.h),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.erp(
                  context: context,
                  size: 10,
                  weight: FontWeight.w500,
                  color: AppColor.erpTextMuted(context),
                  height: 1.4,
                ),
              ),
              Gap(9.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppLocaleKey.newBtn.tr(),
                    style: AppTextStyle.erp(
                      context: context,
                      size: 11,
                      weight: FontWeight.w700,
                      color: accent,
                      height: 1.1,
                    ),
                  ),
                  Gap(3.w),
                  Icon(Icons.arrow_back_rounded, size: 14.r, color: accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  final String label;

  const _OrDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28.r,
      height: 28.r,
      margin: EdgeInsets.symmetric(horizontal: 5.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColor.erpSurface(context),
        shape: BoxShape.circle,
        border: Border.all(color: AppColor.erpBorder(context), width: 1),
      ),
      child: Text(
        label,
        style: AppTextStyle.erp(
          context: context,
          size: 9.5,
          weight: FontWeight.w700,
          color: AppColor.erpTextMuted(context),
          height: 1.1,
        ),
      ),
    );
  }
}
