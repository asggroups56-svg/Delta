// ignore: deprecated_member_use
import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/features/daily_movement/data/models/daily_movement_models.dart';

/// Card holding the three quick actions: receipt voucher, payment voucher
/// and journal entry.
class QuickActionsCard extends StatelessWidget {
  final List<QuickActionData> actions;
  final ValueChanged<QuickActionType> onActionTap;

  const QuickActionsCard({
    super.key,
    required this.actions,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return ErpCard(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      child: Row(
        children: actions.map((action) {
          final accent = action.accent.resolve(context);
          return Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onActionTap(action.type),
                borderRadius: BorderRadius.circular(12.r),
                splashColor: accent.withValues(alpha: 0.08),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconBadge(
                        icon: action.icon,
                        color: accent,
                        size: 42,
                        radius: 12,
                      ),
                      Gap(7.h),
                      Text(
                        action.titleKey.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTextStyle.erp(
                          context: context,
                          size: 11.5,
                          weight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
