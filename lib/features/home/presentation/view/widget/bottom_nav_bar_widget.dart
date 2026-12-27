import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/home/data/models/_nav_item_data_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/nav_bar_Items_row_widget.dart';
class BottomNavBarWidget extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBarWidget({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<NavItemData> _items = [
    NavItemData(
      icon: Icons.grid_view_rounded,
      inactiveIcon: Icons.grid_view_outlined,
      labelAr: 'الرئيسية',
      labelEn: 'Home',
    ),
    NavItemData(
      icon: Icons.business_rounded,
      inactiveIcon: Icons.business_outlined,
      labelAr: 'المنشأة',
      labelEn: 'Profile',
    ),
    NavItemData(
      icon: Icons.account_balance_wallet_rounded,
      inactiveIcon: Icons.account_balance_wallet_outlined,
      labelAr: 'الحركة اليومية',
      labelEn: 'Daily',
    ),
    NavItemData(
      icon: Icons.receipt_long_rounded,
      inactiveIcon: Icons.receipt_long_outlined,
      labelAr: 'الفواتير اليومية',
      labelEn: 'Invoices',
    ),
    NavItemData(
      icon: Icons.analytics_rounded,
      inactiveIcon: Icons.analytics_outlined,
      labelAr: 'التقارير',
      labelEn: 'Reports',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final accentColor = AppColor.primaryColor(context);
    final inactiveColor = AppColor.darkTextColor(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border(
          top: BorderSide(
            color: AppColor.borderColor(context).withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        color: AppColor.cardColor(context),
        padding: EdgeInsets.only(
          top: 6.h,
          bottom: bottomPadding > 0 ? bottomPadding : 10.h,
          left: 8.w,
          right: 8.w,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth / _items.length;
            final activeIndex = isRtl
                ? (_items.length - 1 - currentIndex)
                : currentIndex;
            final leftIndicatorOffset =
                (activeIndex * itemWidth) + (itemWidth - 36.w) / 2;

            return Stack(
              alignment: Alignment.topCenter,
              children: [
                // ── Active Top Indicator Line ────────────────────────────
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  top: 0,
                  left: leftIndicatorOffset,
                  width: 36.w,
                  height: 3.h,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF1E40AF), // Royal Navy
                          Color(0xFF2563EB), // Delta Blue
                        ],
                      ),
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                ),

                // ── Nav Bar Items Row ─────────────────────────────────────
                NavBarItemsRowWidget(items: _items, currentIndex: currentIndex, onTap: onTap, accentColor: accentColor, inactiveColor: inactiveColor),
              ],
            );
          },
        ),
      ),
    );
  }
}

