// ignore: deprecated_member_use
import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

/// Adaptive bottom navigation bar with 5 RTL tabs and a primary active state.
///
/// Tab order (first child renders on the right in RTL):
/// الرئيسية · الحركة اليومية · إعداد دوري · الفواتير اليومية · التقارير
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<_ErpNavTab> _tabs = [
    _ErpNavTab(
      icon: Icons.grid_view_rounded,
      inactiveIcon: Icons.grid_view_outlined,
      labelKey: AppLocaleKey.erpNavHome,
    ),
    _ErpNavTab(
      icon: Icons.account_balance_wallet_rounded,
      inactiveIcon: Icons.account_balance_wallet_outlined,
      labelKey: AppLocaleKey.erpNavDailyMovement,
    ),
    _ErpNavTab(
      icon: Icons.event_repeat_rounded,
      inactiveIcon: Icons.event_repeat_outlined,
      labelKey: AppLocaleKey.erpPeriodicPreparation,
    ),
    _ErpNavTab(
      icon: Icons.receipt_long_rounded,
      inactiveIcon: Icons.receipt_long_outlined,
      labelKey: AppLocaleKey.erpNavDailyInvoices,
    ),
    _ErpNavTab(
      icon: Icons.analytics_rounded,
      inactiveIcon: Icons.analytics_outlined,
      labelKey: AppLocaleKey.erpNavReports,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: AppColor.erpCard(context),
        border: Border(
          top: BorderSide(color: AppColor.erpBorder(context), width: 1),
        ),
      ),
      padding: EdgeInsets.only(
        top: 7.h,
        bottom: bottomInset > 0 ? bottomInset : 10.h,
        left: 6.w,
        right: 6.w,
      ),
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final tab = _tabs[index];
          final selected = index == currentIndex;
          final accent = AppColor.erpPrimary(context);
          final color = selected ? accent : AppColor.erpTextMuted(context);

          return Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTap(index);
                },
                borderRadius: BorderRadius.circular(12.r),
                splashColor: accent.withValues(alpha: 0.08),
                highlightColor: Colors.transparent,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 3.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        padding: EdgeInsets.symmetric(
                          horizontal: selected ? 14.w : 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? accent.withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(11.r),
                        ),
                        child: Icon(
                          selected ? tab.icon : tab.inactiveIcon,
                          size: 21.r,
                          color: color,
                        ),
                      ),
                      Gap(3.h),
                      Text(
                        tab.labelKey.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTextStyle.erp(
                          context: context,
                          size: selected ? 10 : 9.5,
                          weight: selected ? FontWeight.w800 : FontWeight.w600,
                          color: color,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ErpNavTab {
  final IconData icon;
  final IconData inactiveIcon;
  final String labelKey;

  const _ErpNavTab({
    required this.icon,
    required this.inactiveIcon,
    required this.labelKey,
  });
}
