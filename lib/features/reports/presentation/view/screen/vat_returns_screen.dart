import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/reports/data/models/vat_return_model.dart';
import 'package:my_template/features/reports/data/repository/reports_repo.dart';
import 'package:my_template/features/reports/presentation/view/widget/fullscreen_pdf_viewer_screen.dart';

class VatReturnsScreen extends StatefulWidget {
  final ReportsRepo reportsRepo;

  const VatReturnsScreen({super.key, required this.reportsRepo});

  @override
  State<VatReturnsScreen> createState() => _VatReturnsScreenState();
}

class _VatReturnsScreenState extends State<VatReturnsScreen> {
  static const int _pageSize = 10;

  final List<VatReturnModel> _returns = [];
  int _page = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMoreRecords = false;
  int? _printingTransNo;
  int _totalRecords = 0;
  String? _errorMessage;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _loadReturns();
  }

  Future<void> _loadReturns({bool loadMore = false}) async {
    if (_isLoading || _isLoadingMore || (loadMore && !_hasMoreRecords)) {
      return;
    }

    final requestedPage = loadMore ? _page + 1 : 1;
    setState(() {
      if (loadMore) {
        _isLoadingMore = true;
        _errorMessage = null;
      } else {
        _isLoading = true;
        _errorMessage = null;
      }
    });

    final result = await widget.reportsRepo.getVatReturns(
      page: requestedPage,
      pageSize: _pageSize,
    );
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
          _errorMessage = failure.errMessage;
        });
      },
      (response) {
        if (!response.success) {
          setState(() {
            _isLoading = false;
            _isLoadingMore = false;
            _errorMessage = response.message.isNotEmpty
                ? response.message
                : (_isArabic
                      ? 'تعذر تحميل الإقرارات الضريبية.'
                      : 'Could not load VAT returns.');
          });
          return;
        }

        setState(() {
          if (!loadMore) _returns.clear();
          _returns.addAll(response.vatReturns);
          _page = response.page;
          _hasMoreRecords = response.hasMoreRecords;
          _totalRecords = response.totalRecords;
          _isLoading = false;
          _isLoadingMore = false;
          _errorMessage = null;
        });
      },
    );
  }

  Future<void> _printVatReturn(VatReturnModel vatReturn) async {
    final transNo = vatReturn.transNo;
    if (transNo == null || _printingTransNo != null) return;

    setState(() => _printingTransNo = transNo);
    final result = await widget.reportsRepo.getVatReturnReport(
      transNo: transNo,
    );
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() => _printingTransNo = null);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.errMessage)));
      },
      (file) {
        setState(() => _printingTransNo = null);
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => FullscreenPdfViewerScreen(
              file: file,
              title: _isArabic
                  ? 'الإقرار الضريبي رقم $transNo'
                  : 'VAT return #$transNo',
              reportName: 'vat_return_$transNo',
            ),
          ),
        );
      },
    );
  }

  String _date(DateTime? value) {
    if (value == null) return '—';
    return DateFormat('yyyy/MM/dd').format(value);
  }

  String _amount(double? value) {
    if (value == null) return '—';
    return NumberFormat('#,##0.00', _isArabic ? 'ar' : 'en').format(value);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = _isArabic;

    return Scaffold(
      backgroundColor: AppColor.scaffoldColor(context),
      appBar: AppBar(
        backgroundColor: AppColor.scaffoldColor(context),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          isArabic ? 'الإقرارات الضريبية' : 'VAT Returns',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
        ),
        actions: [
          Container(
            margin: EdgeInsetsDirectional.only(end: 12.w),
            decoration: BoxDecoration(
              color: AppColor.cardColor(context),
              shape: BoxShape.circle,
              border: Border.all(color: AppColor.borderColor(context)),
            ),
            child: IconButton(
              tooltip: isArabic ? 'تحديث' : 'Refresh',
              onPressed: _isLoading ? null : () => _loadReturns(),
              icon: Icon(
                Icons.refresh_rounded,
                color: AppColor.primaryColor(context),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadReturns(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
          children: [
            _buildHero(isArabic),
            Gap(24.h),
            _buildListHeading(isArabic),
            Gap(12.h),
            if (_isLoading && _returns.isEmpty)
              _buildLoadingState(isArabic)
            else if (_returns.isEmpty)
              _buildEmptyState(isArabic)
            else ...[
              for (var index = 0; index < _returns.length; index++) ...[
                _VatReturnCard(
                  vatReturn: _returns[index],
                  isArabic: isArabic,
                  date: _date,
                  amount: _amount,
                  isPrinting: _printingTransNo == _returns[index].transNo,
                  onPrint:
                      _printingTransNo == null &&
                          _returns[index].transNo != null
                      ? () => _printVatReturn(_returns[index])
                      : null,
                ),
                if (index < _returns.length - 1) Gap(12.h),
              ],
              if (_errorMessage != null) ...[
                Gap(12.h),
                _buildLoadMoreError(isArabic),
              ] else if (_hasMoreRecords) ...[
                Gap(12.h),
                _buildLoadMoreButton(isArabic),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHero(bool isArabic) {
    final primary = AppColor.primaryColor(context);
    final secondary = AppColor.emeraldTeal;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [primary, secondary],
        ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.22),
            blurRadius: 22,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -34.w,
            top: -50.h,
            child: Container(
              width: 150.r,
              height: 150.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          PositionedDirectional(
            end: 70.w,
            bottom: -72.h,
            child: Container(
              width: 130.r,
              height: 130.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52.r,
                      height: 52.r,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(17.r),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: Colors.white,
                        size: 27.r,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.description_outlined,
                            color: Colors.white,
                            size: 16.r,
                          ),
                          Gap(6.w),
                          Text(
                            isArabic
                                ? '$_totalRecords إقرار'
                                : '$_totalRecords returns',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Gap(18.h),
                Text(
                  isArabic ? 'إقراراتك الضريبية' : 'Your VAT returns',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                Gap(7.h),
                Text(
                  isArabic
                      ? 'تابع الفترات الضريبية وصافي المستحقات من مكان واحد.'
                      : 'Review tax periods and net amounts due in one place.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 12.sp,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListHeading(bool isArabic) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 22.h,
          decoration: BoxDecoration(
            color: AppColor.emeraldTeal,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        Gap(9.w),
        Expanded(
          child: Text(
            isArabic ? 'سجل الإقرارات' : 'Returns history',
            style: TextStyle(
              color: AppColor.titleFormFiledColor(context),
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          isArabic ? '$_totalRecords سجل' : '$_totalRecords records',
          style: TextStyle(
            color: AppColor.darkTextColor(context),
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState(bool isArabic) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 28.h, horizontal: 20.w),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColor.borderColor(context)),
      ),
      child: Column(
        children: [
          SizedBox.square(
            dimension: 30.r,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColor.primaryColor(context),
            ),
          ),
          Gap(14.h),
          Text(
            isArabic ? 'جاري تحميل الإقرارات...' : 'Loading returns...',
            style: TextStyle(
              color: AppColor.darkTextColor(context),
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isArabic) {
    final hasError = _errorMessage != null;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 26.h),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColor.borderColor(context)),
      ),
      child: Column(
        children: [
          Container(
            width: 68.r,
            height: 68.r,
            decoration: BoxDecoration(
              color:
                  (hasError
                          ? AppColor.roseDanger
                          : AppColor.primaryColor(context))
                      .withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasError ? Icons.cloud_off_rounded : Icons.receipt_long_outlined,
              size: 32.r,
              color: hasError
                  ? AppColor.roseDanger
                  : AppColor.primaryColor(context),
            ),
          ),
          Gap(14.h),
          Text(
            hasError
                ? (isArabic ? 'تعذر تحميل الإقرارات' : 'Could not load returns')
                : (isArabic ? 'لا توجد إقرارات بعد' : 'No returns yet'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColor.titleFormFiledColor(context),
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          Gap(6.h),
          Text(
            _errorMessage ??
                (isArabic
                    ? 'ستظهر الإقرارات الضريبية هنا عند توفرها.'
                    : 'Your VAT returns will appear here when available.'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColor.darkTextColor(context),
              fontSize: 12.sp,
              height: 1.5,
            ),
          ),
          if (hasError) ...[
            Gap(16.h),
            OutlinedButton.icon(
              onPressed: () => _loadReturns(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(isArabic ? 'إعادة المحاولة' : 'Try again'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.primaryColor(context),
                side: BorderSide(color: AppColor.primaryColor(context)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadMoreButton(bool isArabic) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _isLoadingMore ? null : () => _loadReturns(loadMore: true),
        icon: _isLoadingMore
            ? SizedBox.square(
                dimension: 16.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColor.primaryColor(context),
                ),
              )
            : const Icon(Icons.expand_more_rounded),
        label: Text(
          isArabic ? 'تحميل المزيد من الإقرارات' : 'Load more returns',
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColor.primaryColor(context),
          backgroundColor: AppColor.cardColor(context),
          side: BorderSide(color: AppColor.borderColor(context)),
          padding: EdgeInsets.symmetric(vertical: 13.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadMoreError(bool isArabic) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColor.roseDanger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColor.roseDanger.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: AppColor.roseDanger),
          Gap(10.w),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(color: AppColor.roseDanger, fontSize: 12.sp),
            ),
          ),
          TextButton(
            onPressed: () => _loadReturns(loadMore: true),
            child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
          ),
        ],
      ),
    );
  }
}

class _VatReturnCard extends StatelessWidget {
  final VatReturnModel vatReturn;
  final bool isArabic;
  final String Function(DateTime?) date;
  final String Function(double?) amount;
  final bool isPrinting;
  final VoidCallback? onPrint;

  const _VatReturnCard({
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
