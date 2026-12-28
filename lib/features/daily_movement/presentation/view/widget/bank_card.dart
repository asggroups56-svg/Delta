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
import 'package:my_template/features/daily_movement/data/models/daily_movement_models.dart';

/// Bank core-module card with the linked accounts count, refresh action and a
/// vertically stacked linked bank accounts with clear tap targets.
class BankCard extends StatelessWidget {
  final List<BankAccountData> accounts;
  final int count;
  final bool isRefreshing;
  final VoidCallback onRefresh;
  final ValueChanged<BankAccountData>? onAccountTap;

  const BankCard({
    super.key,
    required this.accounts,
    required this.count,
    required this.isRefreshing,
    required this.onRefresh,
    this.onAccountTap,
  });

  @override
  Widget build(BuildContext context) {
    return ErpCard(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconBadge(
                  icon: Icons.account_balance_rounded,
                  color: AppColor.erpGreen(context),
                  size: 40,
                  radius: 12,
                ),
                Gap(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocaleKey.bankCard.tr(),
                        style: AppTextStyle.erp(
                          context: context,
                          size: 15.5,
                          weight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      Gap(2.h),
                      Text(
                        AppLocaleKey.erpBankSubtitle.tr(),
                        style: AppTextStyle.erp(
                          context: context,
                          size: 10.5,
                          weight: FontWeight.w500,
                          color: AppColor.erpTextMuted(context),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Gap(8.w),
                CountPill(value: '$count'),
                Gap(8.w),
                _RefreshButton(isRefreshing: isRefreshing, onTap: onRefresh),
              ],
            ),
          ),
          Gap(10.h),
          Divider(height: 1, thickness: 1, color: AppColor.erpBorder(context)),
          Gap(10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Column(
              children: [
                for (var index = 0; index < accounts.length; index++) ...[
                  if (index > 0) Gap(8.h),
                  _BankAccountTile(
                    account: accounts[index],
                    onTap: onAccountTap == null
                        ? null
                        : () => onAccountTap!(accounts[index]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RefreshButton extends StatelessWidget {
  final bool isRefreshing;
  final VoidCallback onTap;

  const _RefreshButton({required this.isRefreshing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final green = AppColor.erpGreen(context);
    if (isRefreshing) {
      return Container(
        width: 36.r,
        height: 36.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: green.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: green.withValues(alpha: 0.28), width: 1),
        ),
        child: SizedBox(
          width: 15.r,
          height: 15.r,
          child: CircularProgressIndicator(strokeWidth: 2, color: green),
        ),
      );
    }

    return Material(
      color: green.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
        side: BorderSide(color: green.withValues(alpha: 0.28), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Tooltip(
        message: AppLocaleKey.erpRefresh.tr(),
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 36.r,
            height: 36.r,
            child: Icon(Icons.refresh_rounded, size: 19.r, color: green),
          ),
        ),
      ),
    );
  }
}

class _BankAccountTile extends StatelessWidget {
  final BankAccountData account;
  final VoidCallback? onTap;

  const _BankAccountTile({required this.account, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final initial = isArabic ? account.initial : account.initialEn;
    final avatarColor = account.accent.resolve(context);

    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 7.h),
      child: Row(
        children: [
          Container(
            width: 34.r,
            height: 34.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: avatarColor,
              shape: BoxShape.circle,
            ),
            child: Text(
              initial,
              style: AppTextStyle.erp(
                context: context,
                size: 13.5,
                weight: FontWeight.w800,
                color: AppColor.erpOnPrimary(context),
                height: 1.1,
              ),
            ),
          ),
          Gap(8.w),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.nameKey.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.erp(
                    context: context,
                    size: 11.5,
                    weight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                Gap(1.h),
                Text(
                  AppLocaleKey.erpAccountNumberPattern.tr(
                    namedArgs: {'number': account.accountNumber},
                  ),
                  maxLines: 1,
                  style: AppTextStyle.erp(
                    context: context,
                    size: 9.5,
                    weight: FontWeight.w500,
                    tabularNumbers: true,
                    color: AppColor.erpTextMuted(context),
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          Gap(4.w),
          Icon(
            isArabic
                ? Icons.arrow_back_ios_new_rounded
                : Icons.arrow_forward_ios_rounded,
            size: 11.r,
            color: AppColor.erpTextSubtle(context),
          ),
        ],
      ),
    );

    final container = Container(
      constraints: BoxConstraints(minHeight: 58.h),
      decoration: BoxDecoration(
        color: AppColor.erpSurfaceHigh(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColor.erpBorder(context), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );

    if (onTap == null) return container;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: container,
      ),
    );
  }
}
