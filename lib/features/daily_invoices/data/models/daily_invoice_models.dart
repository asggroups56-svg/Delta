// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

/// Navigation targets available from the Daily Invoices screen.
enum DailyInvoiceDestination {
  taxInvoice,
  taxPurchases,
  preliminaryInvoices,
  preliminaryInvoiceApproval,
  customers,
  supplierMovements,
  taxableExpenses,
  taxReturns,
  taxReturn,
  withdrawDepositing,
  checkSigning,
  generalJournalWithApproval,
  receiptVoucherWithApproval,
  paymentVoucherWithApproval,
  taxableExpensesWithApproval,
}

class DailyInvoiceItemData {
  final String id;
  final String titleKey;
  final String subtitleKey;
  final IconData icon;
  final ErpAccent accent;
  final DailyInvoiceDestination destination;

  const DailyInvoiceItemData({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.icon,
    required this.accent,
    required this.destination,
  });
}

class DailyInvoiceGroupData {
  final String id;
  final String titleKey;
  final List<DailyInvoiceItemData> items;

  const DailyInvoiceGroupData({
    required this.id,
    required this.titleKey,
    required this.items,
  });
}

/// Mock UI data for the Daily Invoices screen.
class DailyInvoicesData {
  final List<DailyInvoiceGroupData> groups;

  const DailyInvoicesData({required this.groups});

  static const DailyInvoicesData mock = DailyInvoicesData(
    groups: [
      DailyInvoiceGroupData(
        id: 'purchases_partners',
        titleKey: AppLocaleKey.erpGroupPurchasesPartners,
        items: [
          DailyInvoiceItemData(
            id: 'tax_invoice',
            titleKey: AppLocaleKey.erpTaxInvoice,
            subtitleKey: AppLocaleKey.erpTaxInvoiceDesc,
            icon: Icons.qr_code_2_rounded,
            accent: ErpAccent.purple,
            destination: DailyInvoiceDestination.taxInvoice,
          ),
          DailyInvoiceItemData(
            id: 'tax_purchases',
            titleKey: AppLocaleKey.erpTaxPurchases,
            subtitleKey: AppLocaleKey.erpTaxPurchasesDesc,
            icon: Icons.request_quote_rounded,
            accent: ErpAccent.red,
            destination: DailyInvoiceDestination.taxPurchases,
          ),
          DailyInvoiceItemData(
            id: 'preliminary_invoices',
            titleKey: AppLocaleKey.erpPreliminaryInvoices,
            subtitleKey: AppLocaleKey.erpPreliminaryInvoicesDesc,
            icon: Icons.pending_actions_rounded,
            accent: ErpAccent.primary,
            destination: DailyInvoiceDestination.preliminaryInvoices,
          ),
          DailyInvoiceItemData(
            id: 'preliminary_invoice_approval',
            titleKey: AppLocaleKey.erpPreliminaryInvoiceApproval,
            subtitleKey: AppLocaleKey.erpPreliminaryInvoiceApprovalDesc,
            icon: Icons.approval_rounded,
            accent: ErpAccent.purple,
            destination: DailyInvoiceDestination.preliminaryInvoiceApproval,
          ),
          DailyInvoiceItemData(
            id: 'customers',
            titleKey: AppLocaleKey.erpCustomers,
            subtitleKey: AppLocaleKey.erpCustomersDesc,
            icon: Icons.swap_horiz_rounded,
            accent: ErpAccent.green,
            destination: DailyInvoiceDestination.customers,
          ),
          DailyInvoiceItemData(
            id: 'supplier_movements',
            titleKey: AppLocaleKey.erpSupplierMovements,
            subtitleKey: AppLocaleKey.erpSupplierMovementsDesc,
            icon: Icons.local_shipping_rounded,
            accent: ErpAccent.amber,
            destination: DailyInvoiceDestination.supplierMovements,
          ),
        ],
      ),
    ],
  );

  /// Expenses & tax items moved to the Daily Movement screen.
  static const DailyInvoiceGroupData expensesTaxGroup = DailyInvoiceGroupData(
    id: 'expenses_tax',
    titleKey: AppLocaleKey.erpGroupExpensesTax,
    items: [
          DailyInvoiceItemData(
            id: 'taxable_expenses',
            titleKey: AppLocaleKey.erpTaxableExpenses,
            subtitleKey: AppLocaleKey.erpTaxableExpensesDesc,
            icon: Icons.receipt_long_rounded,
            accent: ErpAccent.purple,
            destination: DailyInvoiceDestination.taxableExpenses,
          ),
          DailyInvoiceItemData(
            id: 'tax_returns',
            titleKey: AppLocaleKey.erpTaxReturns,
            subtitleKey: AppLocaleKey.erpTaxReturnsDesc,
            icon: Icons.verified_user_rounded,
            accent: ErpAccent.primary,
            destination: DailyInvoiceDestination.taxReturns,
          ),
          DailyInvoiceItemData(
            id: 'tax_return',
            titleKey: AppLocaleKey.erpTaxReturn,
            subtitleKey: AppLocaleKey.erpTaxReturnDesc,
            icon: Icons.edit_document,
            accent: ErpAccent.green,
            destination: DailyInvoiceDestination.taxReturn,
          ),
          DailyInvoiceItemData(
            id: 'withdraw_depositing',
            titleKey: AppLocaleKey.erpWithdrawDepositing,
            subtitleKey: AppLocaleKey.erpWithdrawDepositingDesc,
            icon: Icons.account_balance_wallet_rounded,
            accent: ErpAccent.green,
            destination: DailyInvoiceDestination.withdrawDepositing,
          ),
          DailyInvoiceItemData(
            id: 'check_signing',
            titleKey: AppLocaleKey.erpCheckSigning,
            subtitleKey: AppLocaleKey.erpCheckSigningDesc,
            icon: Icons.draw_rounded,
            accent: ErpAccent.amber,
            destination: DailyInvoiceDestination.checkSigning,
          ),
          DailyInvoiceItemData(
            id: 'general_journal_with_approval',
            titleKey: AppLocaleKey.erpGeneralJournalWithApproval,
            subtitleKey: AppLocaleKey.erpGeneralJournalWithApprovalDesc,
            icon: Icons.menu_book_rounded,
            accent: ErpAccent.primary,
            destination: DailyInvoiceDestination.generalJournalWithApproval,
          ),
          DailyInvoiceItemData(
            id: 'receipt_voucher_with_approval',
            titleKey: AppLocaleKey.erpReceiptVoucherWithApproval,
            subtitleKey: AppLocaleKey.erpReceiptVoucherWithApprovalDesc,
            icon: Icons.south_west_rounded,
            accent: ErpAccent.green,
            destination: DailyInvoiceDestination.receiptVoucherWithApproval,
          ),
          DailyInvoiceItemData(
            id: 'payment_voucher_with_approval',
            titleKey: AppLocaleKey.erpPaymentVoucherWithApproval,
            subtitleKey: AppLocaleKey.erpPaymentVoucherWithApprovalDesc,
            icon: Icons.north_east_rounded,
            accent: ErpAccent.amber,
            destination: DailyInvoiceDestination.paymentVoucherWithApproval,
          ),
          DailyInvoiceItemData(
            id: 'taxable_expenses_with_approval',
            titleKey: AppLocaleKey.erpTaxableExpensesWithApproval,
            subtitleKey: AppLocaleKey.erpTaxableExpensesWithApprovalDesc,
            icon: Icons.request_quote_rounded,
            accent: ErpAccent.purple,
            destination: DailyInvoiceDestination.taxableExpensesWithApproval,
          ),
        ],
  );
}
