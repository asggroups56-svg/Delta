import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/in_app_web_links.dart';
import 'package:my_template/features/reports/presentation/view/screen/in_app_web_page_screen.dart';

/// Dedicated tab for Periodic Preparation (إعداد دوري) containing the services
/// previously displayed inside [HomeScreen].
class PeriodicPreparationScreen extends StatelessWidget {
  const PeriodicPreparationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColor.erpBackground(context),
      body: Column(
        children: [
          AppHeader(
            icon: Icons.event_repeat_rounded,
            title: AppLocaleKey.erpPeriodicPreparation.tr(),
            subtitle: isAr
                ? 'ترحيل القيود، إلغاء الترحيل، وإعداد موازين المراجعة'
                : 'Journal posting, cancel posting, and trial balance setup',
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 3.5.w,
                            height: 16.h,
                            decoration: BoxDecoration(
                              color: AppColor.primaryColor(context),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                          Gap(8.w),
                          Text(
                            AppLocaleKey.erpPeriodicPreparation.tr(),
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColor.titleFormFiledColor(context),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.cardColor(context),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: AppColor.borderColor(context),
                          ),
                        ),
                        child: Text(
                          isAr ? '3 خدمات' : '3 Services',
                          style: AppTextStyle.erp(
                            context: context,
                            size: 10.5,
                            weight: FontWeight.w600,
                            color: AppColor.erpTextMuted(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Gap(12.h),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColor.cardColor(context),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: AppColor.borderColor(context)),
                      boxShadow: Theme.of(context).brightness == Brightness.dark
                          ? null
                          : [
                              BoxShadow(
                                color: AppColor.titleFormFiledColor(
                                  context,
                                ).withValues(alpha: 0.04),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _PeriodicPreparationTile(
                          icon: Icons.playlist_add_check_rounded,
                          accent: AppColor.erpGreen(context),
                          title: AppLocaleKey.erpJournalPosting.tr(),
                          subtitle: AppLocaleKey.erpJournalPostingDesc.tr(),
                          uri: InAppWebLinks.journalPosting,
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 66.w,
                          color: AppColor.borderColor(context),
                        ),
                        _PeriodicPreparationTile(
                          icon: Icons.undo_rounded,
                          accent: AppColor.erpRed(context),
                          title: AppLocaleKey.erpCancelPosting.tr(),
                          subtitle: AppLocaleKey.erpCancelPostingDesc.tr(),
                          uri: InAppWebLinks.cancelPosting,
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 66.w,
                          color: AppColor.borderColor(context),
                        ),
                        _PeriodicPreparationTile(
                          icon: Icons.balance_rounded,
                          accent: AppColor.erpPurple(context),
                          title: AppLocaleKey.erpTrialBalanceSetup.tr(),
                          subtitle: AppLocaleKey.erpTrialBalanceSetupDesc.tr(),
                          uri: InAppWebLinks.trialBalanceSetup,
                        ),
                      ],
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

class _PeriodicPreparationTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final Uri uri;

  const _PeriodicPreparationTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.uri,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => InAppWebPageScreen(uri: uri, title: title),
          ),
        ),
        splashColor: accent.withValues(alpha: 0.08),
        highlightColor: accent.withValues(alpha: 0.04),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          child: Row(
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: accent.withValues(alpha: 0.25)),
                ),
                child: Icon(icon, size: 20.r, color: accent),
              ),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColor.titleFormFiledColor(context),
                      ),
                    ),
                    Gap(3.h),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColor.darkTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              Gap(10.w),
              Container(
                width: 28.r,
                height: 28.r,
                decoration: BoxDecoration(
                  color: AppColor.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: AppColor.borderColor(context)),
                ),
                child: Icon(
                  isAr
                      ? Icons.arrow_back_ios_new_rounded
                      : Icons.arrow_forward_ios_rounded,
                  size: 12.r,
                  color: AppColor.darkTextColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
