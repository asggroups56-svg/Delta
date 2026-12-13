import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/reports/data/models/vat_return_model.dart';

class VatReturnCard extends StatelessWidget {
  final VatReturnModel vatReturn;
  final bool isArabic;
  final String Function(DateTime?) date;
  final String Function(double?) amount;
  final bool isPrinting;
  final VoidCallback? onPrint;

  const VatReturnCard({
    required this.vatReturn,
    required this.isArabic,
    required this.date,
    required this.amount,
    required this.isPrinting,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    final period = '${date(vatReturn.fromDate)} - ${date(vatReturn.toDate)}';

    return Container(
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColor.borderColor(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: Material(
            color: AppColor.cardColor(context),
            child: ExpansionTile(
              tilePadding: EdgeInsetsDirectional.fromSTEB(
                14.w,
                10.h,
                14.w,
                10.h,
              ),
              childrenPadding: EdgeInsetsDirectional.fromSTEB(
                14.w,
                0,
                14.w,
                16.h,
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'إقرار رقم ${vatReturn.transNo ?? '—'}'
                          : 'Return #${vatReturn.transNo ?? '—'}',
                      style: TextStyle(
                        color: AppColor.titleFormFiledColor(context),
                        fontWeight: FontWeight.w800,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: isArabic ? 'طباعة الإقرار' : 'Print return',
                    onPressed: onPrint,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(
                      width: 36.r,
                      height: 36.r,
                    ),
                    visualDensity: VisualDensity.compact,
                    icon: isPrinting
                        ? SizedBox.square(
                            dimension: 17.r,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColor.primaryColor(context),
                            ),
                          )
                        : Icon(
                            Icons.print_rounded,
                            color: onPrint == null
                                ? AppColor.hintColor(context)
                                : AppColor.primaryColor(context),
                            size: 20.r,
                          ),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: EdgeInsets.only(top: 7.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.date_range_rounded,
                          size: 14.r,
                          color: AppColor.darkTextColor(context),
                        ),
                        Gap(5.w),
                        Expanded(
                          child: Text(
                            period,
                            style: TextStyle(
                              color: AppColor.darkTextColor(context),
                              fontSize: 11.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Gap(8.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.emeraldTeal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(9.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isArabic ? 'صافي المستحق' : 'Net due',
                            style: TextStyle(
                              color: AppColor.darkTextColor(context),
                              fontSize: 10.sp,
                            ),
                          ),
                          Gap(6.w),
                          Text(
                            amount(vatReturn.netDueVat),
                            style: TextStyle(
                              color: AppColor.mintTeal,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              leading: Container(
                width: 46.r,
                height: 46.r,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColor.primaryColor(context).withValues(alpha: 0.14),
                      AppColor.emeraldTeal.withValues(alpha: 0.12),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15.r),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  color: AppColor.emeraldTeal,
                  size: 22.r,
                ),
              ),
              children: [
                Divider(height: 1, color: AppColor.borderColor(context)),
                Gap(12.h),
                Row(
                  children: [
                    Expanded(
                      child: _VatReturnMetric(
                        label: isArabic ? 'إجمالي المبيعات' : 'Total sales',
                        value: amount(vatReturn.salesTotalVal),
                        icon: Icons.trending_up_rounded,
                      ),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: _VatReturnMetric(
                        label: isArabic
                            ? 'إجمالي المشتريات'
                            : 'Total purchases',
                        value: amount(vatReturn.purchaseTotalVal),
                        icon: Icons.shopping_bag_outlined,
                      ),
                    ),
                  ],
                ),
                Gap(10.h),
                Row(
                  children: [
                    Expanded(
                      child: _VatReturnMetric(
                        label: isArabic
                            ? 'ضريبة الفترة الحالية'
                            : 'Current VAT',
                        value: amount(vatReturn.currentPeriodVat),
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: _VatReturnMetric(
                        label: isArabic
                            ? 'تصحيح الفترة السابقة'
                            : 'Previous correction',
                        value: amount(vatReturn.previousCorrectionVat),
                        icon: Icons.edit_calendar_outlined,
                      ),
                    ),
                  ],
                ),
                Gap(10.h),
                Row(
                  children: [
                    Expanded(
                      child: _VatReturnMetric(
                        label: isArabic
                            ? 'ضريبة الفترة السابقة'
                            : 'Previous VAT',
                        value: amount(vatReturn.previousPeriodVat),
                        icon: Icons.history_rounded,
                      ),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: _VatReturnMetric(
                        label: isArabic ? 'تاريخ الإقرار' : 'Return date',
                        value: date(vatReturn.transDate),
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
                      color: AppColor.cardSurfaceColor(context),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic ? 'ملاحظات' : 'Notes',
                          style: TextStyle(
                            color: AppColor.darkTextColor(context),
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Gap(5.h),
                        Text(
                          vatReturn.notes!,
                          style: TextStyle(
                            color: AppColor.titleFormFiledColor(context),
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}class _VatReturnMetric extends StatelessWidget {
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
    return Container(
      constraints: BoxConstraints(minHeight: 88.h),
      padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: AppColor.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColor.borderColor(context).withValues(alpha: 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16.r, color: AppColor.primaryColor(context)),
          Gap(7.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColor.darkTextColor(context),
              fontSize: 10.sp,
            ),
          ),
          Gap(3.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColor.titleFormFiledColor(context),
              fontSize: 12.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
