import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/onboarding/presentation/view/widget/work_flow_step_widget.dart';

class AutomationIllustrationWidget extends StatelessWidget {
  const AutomationIllustrationWidget({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WorkFlowStepWidget(
            icon: Icons.add_shopping_cart_rounded,
            titleKey: 'newPurchaseOrder',
            statusKey: 'receivedAutomatically',
            stepColor: const Color(0xFF38BDF8),
            containerColor: isDark
                ? AppColor.darkPrimaryContainer.withValues(alpha: 0.55)
                : const Color(0xFF38BDF8).withValues(alpha: 0.14),
            isCompleted: true,
          ),
          Gap(14.h),
          WorkFlowStepWidget(
            icon: Icons.receipt_long_rounded,
            titleKey: 'issueInvoiceUpdateStock',
            statusKey: 'realtimeProcessing',
            stepColor: const Color(0xFFFBBF24),
            containerColor: isDark
                ? AppColor.darkWarningContainer.withValues(alpha: 0.65)
                : const Color(0xFFFBBF24).withValues(alpha: 0.16),
            isCompleted: true,
          ),
          Gap(14.h),
          WorkFlowStepWidget(
            icon: Icons.mark_email_read_outlined,
            titleKey: 'sendReportToCustomer',
            statusKey: 'sentSuccessfully',
            stepColor: const Color(0xFF34D399),
            containerColor: isDark
                ? AppColor.darkSuccessContainer.withValues(alpha: 0.65)
                : const Color(0xFF34D399).withValues(alpha: 0.14),
            isCompleted: true,
          ),
        ],
      ),
    );
  }
}
