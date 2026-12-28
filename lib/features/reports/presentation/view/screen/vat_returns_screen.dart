import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/reports/data/models/vat_return_model.dart';
import 'package:my_template/features/reports/data/repository/reports_repo.dart';
import 'package:my_template/features/reports/presentation/view/widget/fullscreen_pdf_viewer_screen.dart';
import 'package:my_template/features/reports/presentation/view/widget/vat_return_card_widget.dart';

class VatReturnsScreen extends StatefulWidget {
  final ReportsRepo reportsRepo;

  const VatReturnsScreen({super.key, required this.reportsRepo});

  @override
  State<VatReturnsScreen> createState() => _VatReturnsScreenState();
}
class _VatReturnsScreenState extends State<VatReturnsScreen> {
  static const int _pageSize = 10;

  final List<VatReturnModel> _returns = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VatReturnModel> get _filteredReturns {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _returns;
    return _returns.where((item) {
      final numStr = (item.transNo ?? '').toString().toLowerCase();
      final fromStr = _date(item.fromDate).toLowerCase();
      final toStr = _date(item.toDate).toLowerCase();
      return numStr.contains(q) || fromStr.contains(q) || toStr.contains(q);
    }).toList();
  }

  double get _lastThreeNetDue {
    double sum = 0;
    final count = _returns.length < 3 ? _returns.length : 3;
    for (var i = 0; i < count; i++) {
      sum += _returns[i].netDueVat ?? 0;
    }
    return sum;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColor.darkBackground
        : AppColor.scaffoldColor(context);
    final visibleReturns = _filteredReturns;

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildHeader(isArabic, isDark),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadReturns(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 28.h),
                children: [
                  _buildHero(isArabic, isDark),
                  Gap(20.h),
                  _buildListHeading(isArabic, isDark),
                  Gap(12.h),
                  _buildSearchField(isArabic, isDark),
                  Gap(14.h),
                  if (_isLoading && _returns.isEmpty)
                    _buildLoadingState(isArabic)
                  else if (visibleReturns.isEmpty)
                    _buildEmptyState(isArabic)
                  else ...[
                    for (var index = 0; index < visibleReturns.length; index++) ...[
                      VatReturnCard(
                        vatReturn: visibleReturns[index],
                        isArabic: isArabic,
                        date: _date,
                        amount: _amount,
                        isPrinting:
                            _printingTransNo == visibleReturns[index].transNo,
                        onPrint:
                            _printingTransNo == null &&
                                visibleReturns[index].transNo != null
                            ? () => _printVatReturn(visibleReturns[index])
                            : null,
                      ),
                      if (index < visibleReturns.length - 1) Gap(12.h),
                    ],
                    if (_errorMessage != null) ...[
                      Gap(12.h),
                      _buildLoadMoreError(isArabic),
                    ] else if (_hasMoreRecords && _searchQuery.isEmpty) ...[
                      Gap(12.h),
                      _buildLoadMoreButton(isArabic),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isArabic, bool isDark) {
    final surface = isDark ? AppColor.darkSurface : AppColor.cardColor(context);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final primary = isDark
        ? AppColor.darkPrimary
        : AppColor.primaryColor(context);
    final green = isDark ? AppColor.darkSuccess : const Color(0xFF059669);
    final greenBg = isDark
        ? AppColor.darkSuccessContainer.withValues(alpha: 0.6)
        : green.withValues(alpha: 0.12);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final muted = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        16.w,
        MediaQuery.paddingOf(context).top + 10.h,
        16.w,
        12.h,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkBackground : surface,
        border: Border(bottom: BorderSide(color: border, width: 1)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(11.r),
            child: Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(11.r),
                border: Border.all(color: border),
              ),
              child: Icon(
                isArabic
                    ? Icons.chevron_right_rounded
                    : Icons.chevron_left_rounded,
                size: 22.r,
                color: titleColor,
              ),
            ),
          ),
          Gap(10.w),
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: greenBg,
              borderRadius: BorderRadius.circular(11.r),
              border: Border.all(color: green.withValues(alpha: 0.25)),
            ),
            child: Icon(Icons.receipt_long_rounded, color: green, size: 20.r),
          ),
          Gap(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'الإقرارات الضريبية' : 'VAT Returns',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                Text(
                  isArabic
                      ? 'الفترات الضريبية وصافي المستحقات'
                      : 'Tax periods & net amounts due',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w500,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          Gap(8.w),
          InkWell(
            onTap: _isLoading ? null : () => _loadReturns(),
            borderRadius: BorderRadius.circular(11.r),
            child: Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(11.r),
                border: Border.all(color: border),
              ),
              child: Icon(Icons.refresh_rounded, color: primary, size: 20.r),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(bool isArabic, bool isDark) {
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

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: border, width: 1),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SubtleGridPainter(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.035)
                    : Colors.black.withValues(alpha: 0.03),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: greenBg,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.description_outlined,
                      color: green,
                      size: 14.r,
                    ),
                    Gap(5.w),
                    Text(
                      isArabic
                          ? '$_totalRecords إقرار'
                          : '$_totalRecords returns',
                      style: TextStyle(
                        color: green,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColor.darkPrimaryContainer.withValues(alpha: 0.5)
                      : primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13.r),
                  border: Border.all(color: primary.withValues(alpha: 0.3)),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  color: primary,
                  size: 22.r,
                ),
              ),
            ],
          ),
          Gap(14.h),
          Text(
            isArabic ? 'إقراراتك الضريبية' : 'Your VAT returns',
            style: TextStyle(
              color: titleColor,
              fontSize: 21.sp,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
          Gap(5.h),
          Text(
            isArabic
                ? 'تابع الفترات الضريبية وصافي المستحقات من مكان واحد.'
                : 'Review tax periods and net amounts due in one place.',
            style: TextStyle(
              color: muted,
              fontSize: 12.sp,
              height: 1.5,
            ),
          ),
          Gap(16.h),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Container(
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
                        isArabic ? 'صافي آخر 3 فترات' : 'Last 3 periods net',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Gap(5.h),
                      Text(
                        _returns.isEmpty
                            ? '—'
                            : NumberFormat('#,##0.00', 'en')
                                .format(_lastThreeNetDue),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w900,
                          color: green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Gap(10.w),
              Expanded(
                flex: 2,
                child: Container(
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
                        isArabic ? 'نسبة الضريبة القياسية' : 'Standard VAT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Gap(5.h),
                      Row(
                        children: [
                          Text(
                            '15%',
                            style: TextStyle(
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w900,
                              color: primary,
                            ),
                          ),
                          Gap(4.w),
                          Text(
                            'VAT',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w800,
                              color: primary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            isArabic ? 'معتمد' : 'OK',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
        ],
      ),
    );
  }

  Widget _buildSearchField(bool isArabic, bool isDark) {
    final surface = isDark ? AppColor.darkSurface : AppColor.cardColor(context);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final muted = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);

    return TextField(
      controller: _searchController,
      onChanged: (v) => setState(() => _searchQuery = v),
      style: TextStyle(color: titleColor, fontSize: 13.sp),
      decoration: InputDecoration(
        hintText: isArabic
            ? 'بحث برقم الإقرار أو الفترة الضريبية...'
            : 'Search by return number or period...',
        hintStyle: TextStyle(color: muted, fontSize: 12.sp),
        prefixIcon: Icon(Icons.search_rounded, color: muted, size: 20.r),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                icon: Icon(Icons.close_rounded, color: muted, size: 18.r),
              )
            : null,
        filled: true,
        fillColor: surface,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: isDark
                ? AppColor.darkPrimary
                : AppColor.primaryColor(context),
          ),
        ),
      ),
    );
  }

  Widget _buildListHeading(bool isArabic, bool isDark) {
    final surface = isDark ? AppColor.darkSurface : AppColor.cardColor(context);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final green = isDark ? AppColor.darkSuccess : const Color(0xFF059669);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final muted = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);

    return Row(
      children: [
        Container(
          width: 3.5.w,
          height: 18.h,
          decoration: BoxDecoration(
            color: green,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        Gap(9.w),
        Expanded(
          child: Text(
            isArabic ? 'سجل الإقرارات' : 'Returns history',
            style: TextStyle(
              color: titleColor,
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: border),
          ),
          child: Text(
            isArabic ? '$_totalRecords سجل' : '$_totalRecords records',
            style: TextStyle(
              color: muted,
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
            ),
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

class _SubtleGridPainter extends CustomPainter {
  final Color color;

  const _SubtleGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.8;
    const step = 22.0;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SubtleGridPainter oldDelegate) =>
      oldDelegate.color != color;
}



