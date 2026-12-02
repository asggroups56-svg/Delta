import 'dart:io';

import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/custom_toast/custom_toast.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/common_methods.dart';
import 'package:my_template/features/home/data/models/banks_data_model.dart';
import 'package:my_template/features/lookup/data/repository/lookup_repo.dart';
import 'package:my_template/features/reports/data/repository/reports_repo.dart';
import 'package:my_template/features/reports/presentation/view/widget/pdf_preview_panel.dart';

import 'banks_slider_widget.dart';

class BankCardWidget extends StatefulWidget {
  const BankCardWidget({super.key});

  @override
  State<BankCardWidget> createState() => _BankCardWidgetState();
}

class _BankCardWidgetState extends State<BankCardWidget> {
  List<BANKSDATAModel> _banks = const [];
  bool _isLoading = true;
  bool _isGeneratingReport = false;
  File? _reportFile;
  String? _reportTitle;
  String? _errorMessage;
  String? _languageCode;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadBanks());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = Localizations.localeOf(context).languageCode;
    if (_languageCode == null) {
      _languageCode = code;
    } else if (_languageCode != code) {
      // The endpoint is localized, so reload when the app language changes.
      _languageCode = code;
      _loadBanks();
    }
  }

  Future<void> _loadBanks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await sl<LookupRepo>().getBanksData(
      languageCode: Localizations.localeOf(context).languageCode,
      pageSize: 10,
    );
    if (!mounted) return;

    result.fold(
      (failure) => setState(() {
        _isLoading = false;
        _errorMessage = failure.errMessage;
      }),
      (banks) => setState(() {
        _isLoading = false;
        _banks = banks;
      }),
    );
  }

  Future<void> _showBankLedgerReport(BANKSDATAModel bank) async {
    if (_isGeneratingReport) return;
    final accountNo = bank.bankAccNo?.toInt();
    if (accountNo == null) {
      CommonMethods.showToast(
        message: _isArabic
            ? 'لا يوجد رقم حساب مرتبط بهذا البنك'
            : 'This bank has no linked account number',
        type: ToastType.warning,
      );
      return;
    }

    setState(() {
      _isGeneratingReport = true;
      _reportFile = null;
      _reportTitle = null;
    });
    final result = await sl<ReportsRepo>().getGeneralLedgerPostingReport(
      fromAccountNo: accountNo,
      toAccountNo: accountNo,
      accountsWithZeroBalances: false,
      ledgerReportType: 1,
      reportPageType: 5,
      reportName: 'AGL021CLP',
      languageCode: Localizations.localeOf(context).languageCode,
      exportType: 'pdf',
    );
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() => _isGeneratingReport = false);
        CommonMethods.showToast(
          message: failure.errMessage,
          type: ToastType.error,
        );
      },
      (file) {
        final bankName = _isArabic
            ? (bank.bankName ?? bank.bankNameEng ?? '')
            : (bank.bankNameEng ?? bank.bankName ?? '');
        final title = _isArabic
            ? 'ح/ الأستاذ إجمالي - $bankName'
            : 'General Ledger Summary - $bankName';
        setState(() {
          _isGeneratingReport = false;
          _reportFile = file;
          _reportTitle = title;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      delay: const Duration(milliseconds: 150),
      duration: const Duration(milliseconds: 350),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColor.cardColor(context),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColor.borderColor(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          AppLocaleKey.bankCard.tr(),
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.bodyMedium(context).copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColor.emeraldTeal,
                          ),
                        ),
                      ),
                      if (!_isLoading && _errorMessage == null) ...[
                        Gap(8.w),
                        _buildCountBadge(),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _isLoading ? null : _loadBanks,
                  tooltip: _isArabic ? 'تحديث البنوك' : 'Refresh banks',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: AppColor.darkTextColor(context),
                    size: 20.r,
                  ),
                ),
              ],
            ),
            Gap(6.h),
            Text(
              AppLocaleKey.bankDesc.tr(),
              style: AppTextStyle.bodySmall(context).copyWith(
                fontSize: 11.sp,
                color: AppColor.darkTextColor(context),
                height: 1.4,
              ),
            ),
            Gap(12.h),
            _buildBanksSection(),
            Gap(14.h),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    label: AppLocaleKey.connectBank.tr(),
                    background: AppColor.emeraldTeal.withValues(alpha: 0.15),
                    border: AppColor.emeraldTeal.withValues(alpha: 0.3),
                    foreground: AppColor.emeraldTeal,
                    bold: true,
                  ),
                ),
                Gap(10.w),
                Expanded(
                  child: _buildActionButton(
                    label: AppLocaleKey.importStatement.tr(),
                    background: AppColor.cardSurfaceColor(context),
                    border: AppColor.borderColor(context),
                    foreground: AppColor.darkTextColor(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppColor.emeraldTeal.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        '${_banks.length}',
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w800,
          color: AppColor.emeraldTeal,
        ),
      ),
    );
  }

  Widget _buildBanksSection() {
    if (_isLoading) {
      return SizedBox(
        height: 48.h,
        child: Center(
          child: SizedBox(
            width: 20.r,
            height: 20.r,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: AppColor.emeraldTeal,
            ),
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        height: 60.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: AppColor.cardSurfaceColor(context),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColor.borderColor(context)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 18.r,
              color: const Color(0xFFDC2626),
            ),
            Gap(8.w),
            Expanded(
              child: Text(
                _isArabic ? 'تعذر تحميل بيانات البنوك' : 'Could not load banks',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppColor.darkTextColor(context),
                ),
              ),
            ),
            TextButton(
              onPressed: _loadBanks,
              child: Text(_isArabic ? 'إعادة المحاولة' : 'Retry'),
            ),
          ],
        ),
      );
    }

    if (_banks.isEmpty) {
      return Container(
        height: 60.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColor.cardSurfaceColor(context),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColor.borderColor(context)),
        ),
        child: Text(
          _isArabic ? 'لا توجد بنوك مسجلة' : 'No banks found',
          style: TextStyle(
            fontSize: 11.sp,
            color: AppColor.darkTextColor(context),
          ),
        ),
      );
    }

    return Column(
      children: [
        BanksSliderWidget(
          banks: _banks,
          onBankTap: _isGeneratingReport ? null : _showBankLedgerReport,
        ),
        if (_isGeneratingReport) ...[
          Gap(10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 16.r,
                height: 16.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColor.emeraldTeal,
                ),
              ),
              Gap(8.w),
              Text(
                _isArabic ? 'جاري إعداد التقرير...' : 'Preparing report...',
                style: AppTextStyle.bodySmall(context),
              ),
            ],
          ),
        ],
        if (_reportFile != null && _reportTitle != null) ...[
          Gap(12.h),
          SizedBox(
            height: 500.h,
            child: PdfPreviewPanel(
              file: _reportFile!,
              title: _reportTitle!,
              onClose: () {
                setState(() {
                  _reportFile = null;
                  _reportTitle = null;
                });
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color background,
    required Color border,
    required Color foreground,
    bool bold = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: border),
      ),
      child: Center(
        child: Text(
          label,
          style: AppTextStyle.bodySmall(context).copyWith(
            fontSize: 11.sp,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: foreground,
          ),
        ),
      ),
    );
  }
}
