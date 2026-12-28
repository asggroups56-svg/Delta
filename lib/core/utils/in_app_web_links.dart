/// In-app web pages that are opened from the accounting dashboard.
///
/// These are server UI routes (not API endpoints), so they keep their full
/// query strings and are opened inside [InAppWebPageScreen].
class InAppWebLinks {
  const InAppWebLinks._();
  static final Uri taxPurchases = Uri.parse(
    'https://asg-delta.com:5002/SalPurcHead/PurchaseIndex',
  );
  static final Uri preliminaryInvoices = Uri.parse(
    'https://asg-delta.com:5002/SalPurcHead/PreliminaryInvoicesIndex',
  );
  static final Uri customersSuppliersTransactions = Uri.parse(
    'https://asg-delta.com:5002/FinanshalTran?CustSuppType=1',
  );
  static final Uri suppliersTransactions = Uri.parse(
    'https://asg-delta.com:5002/FinanshalTran?CustSuppType=2',
  );
  static final Uri vatReturnEdit = Uri.parse(
    'https://asg-delta.com:5002/VatReturn/Edit',
  );
  static final Uri withdrawDepositing = Uri.parse(
    'https://asg-delta.com:5002/WithdrawDepositing',
  );
  static final Uri checkSigning = Uri.parse(
    'https://asg-delta.com:5002/CheckSigning',
  );
  static final Uri generalJournalWithApproval = Uri.parse(
    'https://asg-delta.com:5002/Voucher/Edit?withApproval=true',
  );
  static final Uri receiptVoucherWithApproval = Uri.parse(
    'https://asg-delta.com:5002/CashVoucher/Edit?voucherType=1&withApproval=true',
  );
  static final Uri paymentVoucherWithApproval = Uri.parse(
    'https://asg-delta.com:5002/CashVoucher/Edit?voucherType=2&withApproval=true',
  );
  static final Uri preliminaryInvoicesUnofficial = Uri.parse(
    'https://asg-delta.com:5002/SalPurcHead/PreliminaryInvoicesIndex',
  );
  static final Uri taxableExpensesWithApproval = Uri.parse(
    'https://asg-delta.com:5002/CashVoucher/Edit?voucherType=3&withApproval=true',
  );
  static final Uri journalPosting = Uri.parse(
    'https://asg-delta.com:5002/PeriodicPreparation/JournalPosting',
  );
  static final Uri cancelPosting = Uri.parse(
    'https://asg-delta.com:5002/PeriodicPreparation/CancelPosting',
  );
  static final Uri trialBalanceSetup = Uri.parse(
    'https://asg-delta.com:5002/PeriodicPreparation/TrialBalanceSetup',
  );
}
