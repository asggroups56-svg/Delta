import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/reports/data/models/vat_return_model.dart';

class VatReturnCard extends StatefulWidget {
  final VatReturnModel vatReturn;
  final bool isArabic;
  final String Function(DateTime?) date;
  final String Function(double?) amount;
  final bool isPrinting;
  final VoidCallback? onPrint;

  const VatReturnCard({
    super.key,
    required this.vatReturn,
    required this.isArabic,
    required this.date,
    required this.amount,
    required this.isPrinting,
    required this.onPrint,
  });

  @override
  State<VatReturnCard> createState() => _VatReturnCardState();
}

class _VatReturnCardState extends State<VatReturnCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.cardColor(context);
    final inset = isDark ? AppColor.darkBackground : const Color(0xFFF8FAFC);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final primary = isDark
        ? AppColor.darkPrimary
        : AppColor.primaryColor(context);
    final green = isDark ? AppColor.darkSuccess : const Color(0xFF059669);
    final greenBg = isDark
        ? AppColor.darkSuccessContainer.withValues(alpha: 0.65)
        : green.withValues(alpha: 0.12);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final muted = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);

    final vatReturn = widget.vatReturn;
    final period =
        '${widget.date(vatReturn.fromDate)} - ${widget.date(vatReturn.toDate)}';

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: EdgeInsets.all(14.r),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        color: greenBg,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: green.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: green,
                        size: 21.r,
                      ),
                    ),
                    Gap(12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isArabic
                                ? 'إقرار رقم ${vatReturn.transNo ?? '—'}'
                                : 'Return #${vatReturn.transNo ?? '—'}',
                            style: TextStyle(
                              color: titleColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 15.sp,
                            ),
                          ),
                          Gap(4.h),
                          Row(
                            children: [
                              Icon(
                                Icons.date_range_rounded,
                                size: 13.r,
                                color: muted,
                              ),
                              Gap(5.w),
                              Expanded(
                                child: Text(
                                  period,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Gap(8.w),
                    // Print button box
                    InkWell(
                      onTap: widget.onPrint,
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        width: 34.r,
                        height: 34.r,
                        decoration: BoxDecoration(
                          color: inset,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: border),
                        ),
                        child: widget.isPrinting
                            ? Padding(
                                padding: EdgeInsets.all(8.r),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: primary,
                                ),
                              )
                            : Icon(
                                Icons.print_outlined,
                                color: widget.onPrint == null ? muted : primary,
                                size: 18.r,
                              ),
                      ),
                    ),
                    Gap(6.w),
                    // Expand chevron box
                    Container(
                      width: 30.r,
                      height: 34.r,
                      decoration: BoxDecoration(
                        color: inset,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: border),
                      ),
                      child: Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: muted,
                        size: 18.r,
                      ),
                    ),
                  ],
                ),
                Gap(12.h),
                // Net due inset bar
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: inset,
                    borderRadius: BorderRadius.circular(11.r),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.isArabic ? 'صافي المستحق' : 'Net due',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            widget.amount(vatReturn.netDueVat),
                            style: TextStyle(
                              color: green,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Gap(5.w),
                          Text(
                            widget.isArabic ? 'ر.س' : 'SAR',
                            style: TextStyle(
                              color: muted,
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_expanded) ...[
                  Gap(12.h),
                  Divider(height: 1, color: border),
                  Gap(12.h),
                  Row(
                    children: [
                      Expanded(
                        child: _VatReturnMetric(
                          label: widget.isArabic
                              ? 'إجمالي المبيعات'
                              : 'Total sales',
                          value: widget.amount(vatReturn.salesTotalVal),
                          icon: Icons.trending_up_rounded,
                        ),
                      ),
                      Gap(10.w),
                      Expanded(
                        child: _VatReturnMetric(
                          label: widget.isArabic
                              ? 'إجمالي المشتريات'
                              : 'Total purchases',
                          value: widget.amount(vatReturn.purchaseTotalVal),
                          icon: Icons.shopping_bag_outlined,
                        ),
                      ),
                    ],
                  ),
                  Gap(10.w),
                  Row(
                    children: [
                      Expanded(
                        child: _VatReturnMetric(
                          label: widget.isArabic
                              ? 'ضريبة الفترة الحالية'
                              : 'Current VAT',
                          value: widget.amount(vatReturn.currentPeriodVat),
                          icon: Icons.account_balance_wallet_outlined,
                        ),
                      ),
                      Gap(10.w),
                      Expanded(
                        child: _VatReturnMetric(
                          label: widget.isArabic
                              ? 'تصحيح الفترة السابقة'
                              : 'Previous correction',
                          value: widget.amount(
                            vatReturn.previousCorrectionVat,
                          ),
                          icon: Icons.edit_calendar_outlined,
                        ),
                      ),
                    ],
                  ),
                  Gap(10.w),
                  Row(
                    children: [
                      Expanded(
                        child: _VatReturnMetric(
                          label: widget.isArabic
                              ? 'ضريبة الفترة السابقة'
                              : 'Previous VAT',
                          value: widget.amount(vatReturn.previousPeriodVat),
                          icon: Icons.history_rounded,
                        ),
                      ),
                      Gap(10.w),
                      Expanded(
                        child: _VatReturnMetric(
                          label: widget.isArabic
                              ? 'تاريخ الإقرار'
                              : 'Return date',
                          value: widget.date(vatReturn.transDate),
                          icon: Icons.event_outlined,
                        ),
                      ),
                    ],
                  ),
                  if (vatReturn.notes?.isNotEmpty == true) ...[
                    Gap(10.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: inset,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isArabic ? 'ملاحظات' : 'Notes',
                            style: TextStyle(
                              color: muted,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Gap(5.h),
                          Text(
                            vatReturn.notes!,
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VatReturnMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _VatReturnMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inset = isDark ? AppColor.darkBackground : const Color(0xFFF8FAFC);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final primary = isDark
        ? AppColor.darkPrimary
        : AppColor.primaryColor(context);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final muted = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);

    return Container(
      constraints: BoxConstraints(minHeight: 82.h),
      padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: inset,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16.r, color: primary),
          Gap(7.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: muted, fontSize: 10.sp),
          ),
          Gap(3.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: titleColor,
              fontSize: 12.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
