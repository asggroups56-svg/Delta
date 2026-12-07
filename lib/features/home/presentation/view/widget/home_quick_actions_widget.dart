import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/navigator_methods.dart';

/// A compact launchpad for the tasks users start their day with.
///
/// Every tile routes to a real screen; the AI tile is delegated to the shell so
/// it can open the assistant exactly like the floating button does.
class HomeQuickActionsWidget extends StatelessWidget {
  const HomeQuickActionsWidget({super.key, required this.onAiTap});

  final VoidCallback onAiTap;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    final actions = <_QuickAction>[
      _QuickAction(
        label: isArabic ? 'فاتورة جديدة' : 'New invoice',
        icon: Icons.receipt_long_rounded,
        color: const Color(0xFF2563EB),
        onTap: () =>
            NavigatorMethods.pushNamed(context, RoutesName.createInvoiceScreen),
      ),
      _QuickAction(
        label: isArabic ? 'مسح مستند' : 'Scan document',
        icon: Icons.document_scanner_rounded,
        color: const Color(0xFF0891B2),
        onTap: () =>
            NavigatorMethods.pushNamed(context, RoutesName.scanUploadScreen),
      ),
      _QuickAction(
        label: isArabic ? 'عميل جديد' : 'New customer',
        icon: Icons.person_add_alt_1_rounded,
        color: const Color(0xFF059669),
        onTap: () =>
            NavigatorMethods.pushNamed(context, RoutesName.addLeadScreen),
      ),
      _QuickAction(
        label: isArabic ? 'التقارير' : 'Reports',
        icon: Icons.analytics_rounded,
        color: const Color(0xFF7C3AED),
        onTap: () =>
            NavigatorMethods.pushNamed(context, RoutesName.reportsScreen),
      ),
      _QuickAction(
        label: isArabic ? 'المحاسبة' : 'Accounting',
        icon: Icons.account_balance_wallet_rounded,
        color: const Color(0xFF0F766E),
        onTap: () => NavigatorMethods.pushNamed(
          context,
          RoutesName.accountingDashboardScreen,
        ),
      ),
      _QuickAction(
        label: isArabic ? 'فواتير الشراء' : 'Purchase OCR',
        icon: Icons.qr_code_scanner_rounded,
        color: const Color(0xFFD97706),
        onTap: () =>
            NavigatorMethods.pushNamed(context, RoutesName.purchaseOcrScreen),
      ),
      _QuickAction(
        label: isArabic ? 'دلتا AI' : 'Delta AI',
        icon: Icons.auto_awesome_rounded,
        color: const Color(0xFF4F46E5),
        onTap: onAiTap,
        highlighted: true,
      ),
      _QuickAction(
        label: isArabic ? 'ملف الشركة' : 'Company',
        icon: Icons.apartment_rounded,
        color: const Color(0xFF475569),
        onTap: () => NavigatorMethods.pushNamed(
          context,
          RoutesName.companyProfileScreen,
        ),
      ),
    ];

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 9.w,
        mainAxisSpacing: 9.h,
        mainAxisExtent: 82.h,
      ),
      itemBuilder: (context, index) => _QuickActionTile(action: actions[index]),
    );
  }
}

class _QuickAction {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.highlighted = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool highlighted;
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = AppColor.cardColor(context);
    final foreground = AppColor.titleFormFiledColor(context);
    final accent = action.color;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(15.r),
        child: Ink(
          decoration: BoxDecoration(
            gradient: action.highlighted
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withValues(alpha: isDark ? 0.30 : 0.12),
                      cardColor,
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      cardColor,
                      Color.lerp(cardColor, accent, isDark ? 0.07 : 0.02) ??
                          cardColor,
                    ],
                  ),
            borderRadius: BorderRadius.circular(15.r),
            border: Border.all(
              color:
                  Color.lerp(
                    AppColor.borderColor(context),
                    accent,
                    action.highlighted ? 0.30 : 0.10,
                  ) ??
                  AppColor.borderColor(context),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 9.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 31.r,
                  height: 31.r,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.20 : 0.11),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(action.icon, size: 16.r, color: accent),
                ),
                Gap(7.h),
                Text(
                  action.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 8.6.sp,
                    fontWeight: FontWeight.w700,
                    color: action.highlighted ? accent : foreground,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
