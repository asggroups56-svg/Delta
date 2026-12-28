// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';

/// Summary card at the top of the Reports hub: 78 reports, 15 categories and
/// the primary export button.
class ReportsSummaryCard extends StatelessWidget {
  final int reportCount;
  final int categoryCount;
  final String reportLabel;
  final String categoryLabel;
  final String exportLabel;
  final VoidCallback onExport;

  const ReportsSummaryCard({
    super.key,
    required this.reportCount,
    required this.categoryCount,
    required this.reportLabel,
    required this.categoryLabel,
    required this.exportLabel,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    return ErpCard(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              icon: Icons.description_outlined,
              color: AppColor.erpPrimary(context),
              value: '$reportCount',
              label: reportLabel,
            ),
          ),
          Container(width: 1, height: 32.h, color: AppColor.erpBorder(context)),
          Expanded(
            child: _SummaryMetric(
              icon: Icons.grid_view_rounded,
              color: AppColor.erpGreen(context),
              value: '$categoryCount',
              label: categoryLabel,
            ),
          ),
          Gap(10.w),
          ErpActionButton(
            icon: Icons.download_rounded,
            label: exportLabel,
            filled: true,
            onTap: onExport,
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _SummaryMetric({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17.r, color: color),
        Gap(7.w),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                style: AppTextStyle.erp(
                  context: context,
                  size: 15.5,
                  weight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              Gap(2.h),
              Text(
                label,
                maxLines: 1,
                style: AppTextStyle.erp(
                  context: context,
                  size: 9.5,
                  weight: FontWeight.w500,
                  color: AppColor.erpTextMuted(context),
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dark search field for the Reports hub.
class ReportsSearchFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const ReportsSearchFieldWidget({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: AppColor.erpCard(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColor.erpBorder(context), width: 1),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: 18.r,
            color: AppColor.erpTextMuted(context),
          ),
          Gap(8.w),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              cursorColor: AppColor.erpPrimary(context),
              style: AppTextStyle.erp(
                context: context,
                size: 12.5,
                weight: FontWeight.w500,
                height: 1.3,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: AppTextStyle.erp(
                  context: context,
                  size: 12,
                  weight: FontWeight.w500,
                  color: AppColor.erpTextMuted(context),
                  height: 1.3,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return InkWell(
                onTap: onClear,
                borderRadius: BorderRadius.circular(20.r),
                child: Padding(
                  padding: EdgeInsets.all(4.r),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16.r,
                    color: AppColor.erpTextMuted(context),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Empty state shown when the search has no matching report or category.
class ReportsEmptyStateWidget extends StatelessWidget {
  final String title;
  final String subtitle;

  const ReportsEmptyStateWidget({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconBadge(
            icon: Icons.search_off_rounded,
            color: AppColor.erpTextMuted(context),
            size: 62,
            radius: 31,
            iconSize: 28,
          ),
          Gap(14.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyle.erp(
              context: context,
              size: 13.5,
              weight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          Gap(6.h),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyle.erp(
              context: context,
              size: 11.5,
              weight: FontWeight.w500,
              color: AppColor.erpTextMuted(context),
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
