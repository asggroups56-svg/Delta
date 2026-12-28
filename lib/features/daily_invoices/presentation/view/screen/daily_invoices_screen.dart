import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/in_app_web_links.dart';
import 'package:my_template/features/daily_invoices/data/models/daily_invoice_models.dart';
import 'package:my_template/features/daily_invoices/presentation/view/cubit/daily_invoices_cubit.dart';
import 'package:my_template/features/daily_invoices/presentation/view/cubit/daily_invoices_state.dart';
import 'package:my_template/features/daily_invoices/presentation/view/widget/invoice_group_card.dart';
import 'package:my_template/features/reports/data/repository/reports_repo.dart';
import 'package:my_template/features/reports/presentation/view/screen/cash_voucher_webview_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/in_app_web_page_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/vat_returns_screen.dart';

/// Dark-themed Daily Invoices screen with the purchases/partners and
/// expenses/tax groups.
class DailyInvoicesScreen extends StatelessWidget {
  const DailyInvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DailyInvoicesCubit>(
      create: (_) => DailyInvoicesCubit(),
      child: const _DailyInvoicesView(),
    );
  }
}

class _DailyInvoicesView extends StatelessWidget {
  const _DailyInvoicesView();

  void _openWebPage(BuildContext context, Uri uri, String title) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => InAppWebPageScreen(uri: uri, title: title),
      ),
    );
  }

  void _openCashVoucher(BuildContext context, int voucherType) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CashVoucherWebViewScreen(voucherType: voucherType),
      ),
    );
  }

  void _openVatReturns(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => VatReturnsScreen(reportsRepo: sl<ReportsRepo>()),
      ),
    );
  }

  void _onItemTap(BuildContext context, DailyInvoiceItemData item) {
    final title = item.titleKey.tr();
    switch (item.destination) {
      case DailyInvoiceDestination.taxPurchases:
        _openWebPage(context, InAppWebLinks.taxPurchases, title);
      case DailyInvoiceDestination.preliminaryInvoices:
        _openWebPage(context, InAppWebLinks.preliminaryInvoices, title);
      case DailyInvoiceDestination.customers:
        _openWebPage(
          context,
          InAppWebLinks.customersSuppliersTransactions,
          title,
        );
      case DailyInvoiceDestination.supplierMovements:
        _openWebPage(context, InAppWebLinks.suppliersTransactions, title);
      case DailyInvoiceDestination.taxableExpenses:
        _openCashVoucher(context, 3);
      case DailyInvoiceDestination.taxReturns:
        _openVatReturns(context);
      case DailyInvoiceDestination.taxReturn:
        _openWebPage(context, InAppWebLinks.vatReturnEdit, title);
      case DailyInvoiceDestination.withdrawDepositing:
        _openWebPage(context, InAppWebLinks.withdrawDepositing, title);
      case DailyInvoiceDestination.checkSigning:
        _openWebPage(context, InAppWebLinks.checkSigning, title);
      case DailyInvoiceDestination.generalJournalWithApproval:
        _openWebPage(context, InAppWebLinks.generalJournalWithApproval, title);
      case DailyInvoiceDestination.receiptVoucherWithApproval:
        _openWebPage(context, InAppWebLinks.receiptVoucherWithApproval, title);
      case DailyInvoiceDestination.paymentVoucherWithApproval:
        _openWebPage(context, InAppWebLinks.paymentVoucherWithApproval, title);
      case DailyInvoiceDestination.taxableExpensesWithApproval:
        _openWebPage(context, InAppWebLinks.taxableExpensesWithApproval, title);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.erpBackground(context),
      body: Column(
        children: [
          AppHeader(
            icon: Icons.receipt_long_rounded,
            title: AppLocaleKey.erpDailyInvoicesTitle.tr(),
            subtitle: AppLocaleKey.erpDailyInvoicesSubtitle.tr(),
          ),
          Expanded(
            child: BlocBuilder<DailyInvoicesCubit, DailyInvoicesState>(
              builder: (context, state) {
                final groups = state.data.groups;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < groups.length; i++) ...[
                        if (i > 0) Gap(18.h),
                        SectionTitle(title: groups[i].titleKey.tr()),
                        Gap(9.h),
                        InvoiceGroupCard(
                          items: groups[i].items,
                          onItemTap: (item) => _onItemTap(context, item),
                        ),
                      ],
                    ],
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
