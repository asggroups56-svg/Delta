/// In-app web pages that are opened from the accounting dashboard.
///
/// These are server UI routes (not API endpoints), so they keep their full
/// query strings and are opened inside [InAppWebPageScreen].
class InAppWebLinks {
  const InAppWebLinks._();

  static final Uri taxPurchases = Uri.parse(
    'https://asg-delta.com:5001/SalPurcHead/PurchaseIndex',
  );

  static final Uri preliminaryInvoices = Uri.parse(
    'https://asg-delta.com:5001/SalPurcHead/PreliminaryInvoicesIndex',
  );

  static final Uri customersSuppliersTransactions = Uri.parse(
    'https://asg-delta.com:5001/FinanshalTran?CustSuppType=1',
  );

  static final Uri suppliersTransactions = Uri.parse(
    'https://asg-delta.com:5001/FinanshalTran?CustSuppType=2',
  );

  static final Uri vatReturnEdit = Uri.parse(
    'https://asg-delta.com:5001/VatReturn/Edit',
  );

  static final Uri withdrawDepositing = Uri.parse(
    'https://asg-delta.com:5001/WithdrawDepositing',
  );

  static final Uri checkSigning = Uri.parse(
    'https://asg-delta.com:5001/CheckSigning',
  );
}
