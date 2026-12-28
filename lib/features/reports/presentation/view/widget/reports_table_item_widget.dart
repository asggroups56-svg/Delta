import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

/// Report row displayed inside an expanded category card (dark ERP theme).
class ReportsTableItemWidget extends StatelessWidget {
  final String title;
  final String description;
  final String? reportCode;
  final IconData? icon;
  final Color? accent;
  final String searchQuery;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onExportPdf;
  final ValueChanged<String> onExportFormat;

  const ReportsTableItemWidget({
    super.key,
    required this.title,
    this.description = '',
    this.reportCode,
    this.icon,
    this.accent,
    this.searchQuery = '',
    this.isSelected = false,
    required this.onSelect,
    required this.onExportPdf,
    required this.onExportFormat,
  });

  Future<void> _showExportFormats(BuildContext context) async {
    final formats = <(String, IconData, String, Color)>[
      ('pdf', Icons.picture_as_pdf_rounded, 'PDF', AppColor.erpRed(context)),
      (
        'excel',
        Icons.table_chart_rounded,
        AppLocaleKey.erpFormatExcel.tr(),
        AppColor.erpGreen(context),
      ),
      (
        'word',
        Icons.description_rounded,
        AppLocaleKey.erpFormatWord.tr(),
        AppColor.erpPrimary(context),
      ),
      (
        'excelformatted',
        Icons.grid_on_rounded,
        AppLocaleKey.erpFormatExcelPro.tr(),
        AppColor.erpPurple(context),
      ),
    ];

    final selectedFormat = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
        decoration: BoxDecoration(
          color: AppColor.erpCard(context),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
          border: Border(
            top: BorderSide(color: AppColor.erpBorder(context), width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColor.erpBorder(context),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              Gap(14.h),
              Text(
                AppLocaleKey.exportReport.tr(),
                style: AppTextStyle.erp(
                  context: context,
                  size: 15,
                  weight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
              Gap(3.h),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.erp(
                  context: context,
                  size: 11,
                  weight: FontWeight.w500,
                  color: AppColor.erpTextMuted(context),
                  height: 1.3,
                ),
              ),
              Gap(12.h),
              for (final (format, formatIcon, label, color) in formats)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Material(
                    color: color.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      side: BorderSide(
                        color: color.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12.r),
                      onTap: () => Navigator.pop(sheetContext, format),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 9.h,
                        ),
                        child: Row(
                          children: [
                            IconBadge(
                              icon: formatIcon,
                              color: color,
                              size: 34,
                              radius: 10,
                            ),
                            Gap(10.w),
                            Expanded(
                              child: Text(
                                label,
                                style: AppTextStyle.erp(
                                  context: context,
                                  size: 12.5,
                                  weight: FontWeight.w600,
                                  height: 1.3,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_left_rounded,
                              color: AppColor.erpTextSubtle(context),
                              size: 19.r,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (selectedFormat == null || !context.mounted) return;
    if (selectedFormat == 'pdf') {
      onExportPdf();
    } else {
      onExportFormat(selectedFormat);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tint = accent ?? AppColor.erpPrimary(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          onSelect();
          onExportPdf();
        },
        onLongPress: () => _showExportFormats(context),
        borderRadius: BorderRadius.circular(11.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: isSelected
                ? tint.withValues(alpha: 0.10)
                : AppColor.erpSurface(context),
            borderRadius: BorderRadius.circular(11.r),
            border: Border.all(
              color: isSelected
                  ? tint.withValues(alpha: 0.45)
                  : AppColor.erpBorderSoft(context),
              width: 1,
            ),
          ),
          padding: EdgeInsetsDirectional.fromSTEB(9.w, 9.h, 9.w, 9.h),
          child: Row(
            children: [
              IconBadge(
                icon: icon ?? Icons.description_outlined,
                color: tint,
                size: 34,
                radius: 10,
              ),
              Gap(10.w),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHighlightedTitle(context, title, tint),
                    if (description.trim().isNotEmpty) ...[
                      Gap(2.h),
                      Text(
                        description,
                        maxLines: 1,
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
                    if (reportCode != null && reportCode!.isNotEmpty) ...[
                      Gap(2.h),
                      Text(
                        AppLocaleKey.erpReportCodePattern.tr(
                          namedArgs: {'code': reportCode!},
                        ),
                        maxLines: 1,
                        style: AppTextStyle.erp(
                          context: context,
                          size: 9,
                          weight: FontWeight.w500,
                          color: AppColor.erpTextMuted(context),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedTitle(BuildContext context, String text, Color tint) {
    final query = searchQuery.trim();
    final baseStyle = AppTextStyle.erp(
      context: context,
      size: 12.5,
      weight: isSelected ? FontWeight.w800 : FontWeight.w700,
      color: isSelected ? tint : AppColor.erpTextPrimary(context),
      height: 1.3,
    );

    if (query.isEmpty) {
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final matchIndex = lowerText.indexOf(lowerQuery);
    if (matchIndex < 0) {
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }

    final matchEnd = matchIndex + lowerQuery.length;
    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: text.substring(0, matchIndex)),
          TextSpan(
            text: text.substring(matchIndex, matchEnd),
            style: baseStyle.copyWith(
              color: AppColor.erpPrimary(context),
              fontWeight: FontWeight.w800,
              backgroundColor: AppColor.erpPrimary(
                context,
              ).withValues(alpha: 0.16),
            ),
          ),
          TextSpan(text: text.substring(matchEnd)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
