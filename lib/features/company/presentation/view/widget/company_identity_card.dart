import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/features/company/data/models/company_profile_data.dart';

/// Company identity card: name, English name, location and CR/VAT/config chips.
class CompanyIdentityCard extends StatelessWidget {
  final CompanyProfileData data;

  const CompanyIdentityCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return ErpCard(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColor.erpPrimary(context).withValues(alpha: 0.24),
          width: 1,
        ),
        boxShadow: AppColor.erpCardShadow(context),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            AppColor.erpPrimary(context).withValues(alpha: 0.15),
            AppColor.erpCard(context),
            AppColor.erpCard(context),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: Icons.apartment_rounded,
                color: AppColor.erpPrimary(context),
                size: 44,
                radius: 13,
              ),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.nameKey.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.erp(
                        context: context,
                        size: 15.5,
                        weight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    Gap(2.h),
                    Text(
                      data.nameEnKey.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.erp(
                        context: context,
                        size: 10.5,
                        weight: FontWeight.w500,
                        color: AppColor.erpTextMuted(context),
                        height: 1.3,
                      ),
                    ),
                    Gap(4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 12.r,
                          color: AppColor.erpPrimary(context),
                        ),
                        Gap(4.w),
                        Expanded(
                          child: Text(
                            data.locationKey.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.erp(
                              context: context,
                              size: 10.5,
                              weight: FontWeight.w500,
                              color: AppColor.erpTextSecondary(context),
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gap(12.h),
          Wrap(
            spacing: 7.w,
            runSpacing: 6.h,
            children: [
              _IdentityChip(
                icon: Icons.business_center_rounded,
                label: AppLocaleKey.erpChipCr.tr(
                  namedArgs: {'value': data.commercialRegistration},
                ),
              ),
              _IdentityChip(
                icon: Icons.receipt_long_rounded,
                label: AppLocaleKey.erpChipVat.tr(
                  namedArgs: {'value': data.taxNumber},
                ),
              ),
              _IdentityChip(
                icon: Icons.tune_rounded,
                label: AppLocaleKey.erpChipConfig.tr(
                  namedArgs: {'value': data.configId},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IdentityChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _IdentityChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColor.erpPrimary(context).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColor.erpPrimary(context).withValues(alpha: 0.24),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.r, color: AppColor.erpPrimary(context)),
          Gap(4.w),
          Text(
            label,
            style: AppTextStyle.erp(
              context: context,
              size: 10,
              weight: FontWeight.w700,
              color: AppColor.erpTextPrimary(context),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
