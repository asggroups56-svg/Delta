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

import 'accounting_ui.dart';
import 'banks_slider_widget.dart';

class BankCardWidget extends StatefulWidget {
  const BankCardWidget({super.key});

  @override
  State<BankCardWidget> createState() => _BankCardWidgetState();
}

class _BankCardWidgetState extends State<BankCardWidget> {
  static const _accent = AppColor.emeraldTeal;

  List<BANKSDATAModel> _banks = const [];
  bool _isLoading = true;
  bool _isGeneratingReport = false;
  File? _reportFile;
  String? _reportTitle;
  int? _selectedBankAccNo;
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
      (banks) {
        final seen = <String>{};
        final uniqueBanks = banks.where((b) {
          final accNo = b.bankAccNo?.toInt();
          final name = (b.bankName ?? b.bankNameEng ?? '').trim();
          final key = accNo != null ? 'acc_$accNo' : 'name_$name';
          return seen.add(key);
        }).toList();
        setState(() {
          _isLoading = false;
          _banks = uniqueBanks;
        });
      },
    );
  }

  Future<void> _showBankLedgerReport(BANKSDATAModel bank) async {
    if (_isGeneratingReport) return;
    final accountNo = bank.bankAccNo?.toInt();
    if (_selectedBankAccNo == accountNo && _reportFile != null) {
      return;
    }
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
      _selectedBankAccNo = accountNo;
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
      child: AccountingCardShell(
        accent: _accent,
        icon: Icons.account_balance_rounded,
        title: AppLocaleKey.bankCard.tr(),
        subtitle: AppLocaleKey.bankDesc.tr(),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!_isLoading && _errorMessage == null) ...[
              _buildCountBadge(),
              Gap(6.w),
            ],
            _buildRefreshButton(context),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildBanksSection(context),
            Gap(14.h),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    context,
                    icon: Icons.link_rounded,
                    label: AppLocaleKey.connectBank.tr(),
                    background: _accent.withValues(alpha: 0.10),
                    border: _accent.withValues(alpha: 0.20),
                    foreground: _accent,
                    bold: true,
                  ),
                ),
                Gap(10.w),
                Expanded(
                  child: _buildActionButton(
                    context,
                    icon: Icons.upload_file_rounded,
                    label: AppLocaleKey.importStatement.tr(),
                    background: AppColor.cardSurfaceColor(context),
                    border: AppColor.borderColor(context),
                    foreground: AppColor.titleFormFiledColor(context),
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
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: _accent.withValues(alpha: 0.18)),
      ),
      child: Text(
        '${_banks.length}',
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w800,
          color: _accent,
          fontFamily: 'Tajawal',
        ),
      ),
    );
  }

  Widget _buildRefreshButton(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isLoading ? null : _loadBanks,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          padding: EdgeInsets.all(7.r),
          decoration: BoxDecoration(
            color: _accent.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: _accent.withValues(alpha: 0.16)),
          ),
          child: _isLoading
              ? SizedBox(
                  width: 14.r,
                  height: 14.r,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _accent,
                  ),
                )
              : Icon(Icons.refresh_rounded, size: 16.r, color: _accent),
        ),
      ),
    );
  }

  Widget _buildBanksSection(BuildContext context) {
    if (_isLoading) {
      return _stateCard(
        context,
        icon: Icons.sync_rounded,
        iconColor: _accent,
        title: _isArabic ? 'جاري تحميل البنوك' : 'Loading bank accounts',
        subtitle: _isArabic
            ? 'يتم جلب الحسابات المرتبطة من الخادم'
            : 'Fetching connected accounts from the server',
        trailing: SizedBox(
          width: 18.r,
          height: 18.r,
          child: CircularProgressIndicator(strokeWidth: 2.2, color: _accent),
        ),
      );
    }

    if (_errorMessage != null) {
      return _stateCard(
        context,
        icon: Icons.cloud_off_rounded,
        iconColor: AppColor.roseDanger,
        title: _isArabic ? 'تعذر تحميل بيانات البنوك' : 'Could not load banks',
        subtitle: _isArabic
            ? 'تحقق من الاتصال ثم أعد المحاولة'
            : 'Check your connection and try again',
        trailing: TextButton(
          onPressed: _loadBanks,
          style: TextButton.styleFrom(
            foregroundColor: _accent,
            textStyle: TextStyle(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w800,
              fontFamily: 'Tajawal',
            ),
          ),
          child: Text(_isArabic ? 'إعادة المحاولة' : 'Retry'),
        ),
      );
    }

    if (_banks.isEmpty) {
      return _stateCard(
        context,
        icon: Icons.account_balance_wallet_outlined,
        iconColor: _accent,
        title: _isArabic ? 'لا توجد بنوك مسجلة' : 'No banks connected yet',
        subtitle: _isArabic
            ? 'اربط حسابك البنكي لعرض الأرصدة والتقارير'
            : 'Connect a bank account to see balances and reports',
        trailing: Icon(Icons.arrow_forward_rounded, size: 16.r, color: _accent),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  color: _accent,
                ),
              ),
              Gap(8.w),
              Text(
                _isArabic ? 'جاري إعداد التقرير...' : 'Preparing report...',
                style: TextStyle(
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColor.darkTextColor(context),
                  fontFamily: 'Tajawal',
                ),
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

  Widget _stateCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: AppColor.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColor.borderColor(context)),
      ),
      child: Row(
        children: [
          AccountingIconTile(accent: iconColor, icon: icon, size: 34),
          Gap(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColor.titleFormFiledColor(context),
                    fontFamily: 'Tajawal',
                  ),
                ),
                Gap(2.h),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColor.darkTextColor(context),
                    fontFamily: 'Tajawal',
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[Gap(8.w), trailing],
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color background,
    required Color border,
    required Color foreground,
    bool bold = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14.r, color: foreground),
          Gap(6.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.bodySmall(context).copyWith(
                fontSize: 10.5.sp,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: foreground,
                fontFamily: 'Tajawal',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
