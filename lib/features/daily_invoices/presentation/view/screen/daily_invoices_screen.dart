import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/in_app_web_links.dart';
import 'package:my_template/features/daily_invoices/data/models/daily_invoice_models.dart';
import 'package:my_template/features/daily_invoices/presentation/view/cubit/daily_invoices_cubit.dart';
import 'package:my_template/features/daily_invoices/presentation/view/cubit/daily_invoices_state.dart';
import 'package:my_template/features/daily_invoices/presentation/view/widget/invoice_group_card.dart';
import 'package:my_template/features/reports/presentation/view/screen/in_app_web_page_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/tax_invoice_webview_screen.dart';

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

  void _openTaxInvoice(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const TaxInvoiceWebViewScreen()),
    );
  }

  void _onItemTap(BuildContext context, DailyInvoiceItemData item) {
    final title = item.titleKey.tr();
    switch (item.destination) {
      case DailyInvoiceDestination.taxInvoice:
        _openTaxInvoice(context);
      case DailyInvoiceDestination.taxPurchases:
        _openWebPage(context, InAppWebLinks.taxPurchases, title);
      case DailyInvoiceDestination.preliminaryInvoices:
        _openWebPage(context, InAppWebLinks.preliminaryInvoices, title);
      case DailyInvoiceDestination.preliminaryInvoiceApproval:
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
      case DailyInvoiceDestination.taxReturns:
      case DailyInvoiceDestination.taxReturn:
      case DailyInvoiceDestination.withdrawDepositing:
      case DailyInvoiceDestination.checkSigning:
      case DailyInvoiceDestination.generalJournalWithApproval:
      case DailyInvoiceDestination.receiptVoucherWithApproval:
      case DailyInvoiceDestination.paymentVoucherWithApproval:
      case DailyInvoiceDestination.taxableExpensesWithApproval:
        break;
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
