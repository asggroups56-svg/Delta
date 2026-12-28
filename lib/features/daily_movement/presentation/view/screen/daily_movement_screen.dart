// ignore: deprecated_member_use
import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/custom_toast/custom_toast.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/common_methods.dart';
import 'package:my_template/core/utils/in_app_web_links.dart';
import 'package:my_template/features/daily_movement/data/models/daily_movement_models.dart';
import 'package:my_template/features/daily_movement/presentation/view/cubit/daily_movement_cubit.dart';
import 'package:my_template/features/daily_movement/presentation/view/cubit/daily_movement_state.dart';
import 'package:my_template/features/daily_movement/presentation/view/widget/bank_card.dart';
import 'package:my_template/features/daily_movement/presentation/view/widget/purchases_card.dart';
import 'package:my_template/features/daily_movement/presentation/view/widget/quick_actions_card.dart';
import 'package:my_template/features/home/presentation/view/widget/upload_invoice_bottom_sheet_widget.dart';
import 'package:my_template/features/reports/data/repository/reports_repo.dart';
import 'package:my_template/features/reports/presentation/view/screen/cash_voucher_webview_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/general_journal_webview_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/in_app_web_page_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/tax_invoice_webview_screen.dart';
import 'package:my_template/features/reports/presentation/view/widget/fullscreen_pdf_viewer_screen.dart';

/// Dark-themed Daily Movement screen (quick actions, purchases, banks).
class DailyMovementScreen extends StatelessWidget {
  const DailyMovementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DailyMovementCubit>(
      create: (_) => DailyMovementCubit(),
      child: const _DailyMovementView(),
    );
  }
}

class _DailyMovementView extends StatefulWidget {
  const _DailyMovementView();

  @override
  State<_DailyMovementView> createState() => _DailyMovementViewState();
}

class _DailyMovementViewState extends State<_DailyMovementView> {
  bool _isGeneratingBankReport = false;

  Future<void> _openBankReport(BankAccountData account) async {
    if (_isGeneratingBankReport) return;
    final isArabic = context.locale.languageCode == 'ar';
    final digits = account.accountNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final accountNo = int.tryParse(digits);
    if (accountNo == null) {
      CommonMethods.showToast(
        message: isArabic
            ? 'لا يوجد رقم حساب مرتبط بهذا البنك'
            : 'This bank has no linked account number',
        type: ToastType.warning,
      );
      return;
    }

    setState(() => _isGeneratingBankReport = true);
    CommonMethods.showToast(
      message: isArabic ? 'جاري إعداد تقرير البنك...' : 'Generating bank report...',
    );

    final result = await sl<ReportsRepo>().getGeneralLedgerPostingReport(
      fromAccountNo: accountNo,
      toAccountNo: accountNo,
      accountsWithZeroBalances: false,
      ledgerReportType: 1,
      reportPageType: 5,
      reportName: 'AGL021CLP',
      languageCode: context.locale.languageCode,
      exportType: 'pdf',
    );
    if (!mounted) return;
    setState(() => _isGeneratingBankReport = false);

    result.fold(
      (failure) {
        CommonMethods.showToast(
          message: failure.errMessage,
          type: ToastType.error,
        );
      },
      (file) {
        final bankName = account.nameKey.tr();
        final title = isArabic
            ? 'ح/ الأستاذ إجمالي - $bankName'
            : 'General Ledger Summary - $bankName';
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => FullscreenPdfViewerScreen(
              file: file,
              title: title,
              reportName: 'AGL021CLP_$accountNo',
            ),
          ),
        );
      },
    );
  }

  void _openCashVoucher(BuildContext context, int voucherType) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CashVoucherWebViewScreen(voucherType: voucherType),
      ),
    );
  }

  void _openGeneralJournal(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const GeneralJournalWebViewScreen(),
      ),
    );
  }

  void _openTaxInvoice(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const TaxInvoiceWebViewScreen()),
    );
  }

  void _openPreliminaryInvoiceApproval(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => InAppWebPageScreen(
          uri: InAppWebLinks.preliminaryInvoices,
          title: AppLocaleKey.erpPreliminaryInvoiceApproval.tr(),
        ),
      ),
    );
  }

  void _onQuickAction(BuildContext context, QuickActionType type) {
    switch (type) {
      case QuickActionType.receiptVoucher:
        _openCashVoucher(context, 1);
      case QuickActionType.paymentVoucher:
        _openCashVoucher(context, 2);
      case QuickActionType.journalEntry:
        _openGeneralJournal(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.erpBackground(context),
      body: Column(
        children: [
          AppHeader(
            icon: Icons.account_balance_wallet_rounded,
            title: AppLocaleKey.erpDailyMovementTitle.tr(),
            subtitle: AppLocaleKey.erpDailyMovementSubtitle.tr(),
          ),
          Expanded(
            child: BlocBuilder<DailyMovementCubit, DailyMovementState>(
              builder: (context, state) {
                final cubit = context.read<DailyMovementCubit>();
                return RefreshIndicator(
                  color: AppColor.erpPrimary(context),
                  backgroundColor: AppColor.erpCard(context),
                  onRefresh: cubit.refresh,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 20.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionTitle(
                          title: AppLocaleKey.erpQuickActionsTitle.tr(),
                        ),
                        Gap(9.h),
                        QuickActionsCard(
                          actions: state.data.quickActions,
                          onActionTap: (type) => _onQuickAction(context, type),
                        ),
                        Gap(16.h),
                        SectionTitle(title: AppLocaleKey.erpCoreModules.tr()),
                        Gap(9.h),
                        PurchasesCard(
                          onTaxInvoiceTap: () => _openTaxInvoice(context),
                          onUploadTap: () =>
                              UploadInvoiceBottomSheetWidget.show(context),
                        ),
                        Gap(12.h),
                        BankCard(
                          accounts: state.data.bankAccounts,
                          count: state.data.bankCount,
                          isRefreshing:
                              state.isRefreshing || _isGeneratingBankReport,
                          onRefresh: cubit.refresh,
                          onAccountTap: _openBankReport,
                        ),
                        Gap(12.h),
                        PreliminaryInvoiceCard(
                          onTap: () => _openPreliminaryInvoiceApproval(context),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
