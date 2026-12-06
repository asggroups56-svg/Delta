/// In-app web pages that are opened from the accounting dashboard.
///
/// These are server UI routes (not API endpoints), so they keep their full
/// query strings and are opened inside [InAppWebPageScreen].
class InAppWebLinks {
  const InAppWebLinks._();

  static final Uri taxPurchases = Uri.parse(
    'https://delta-icloud.com:5002/SalPurcHead/PurchaseIndex',
  );

  static final Uri preliminaryInvoices = Uri.parse(
    'https://delta-icloud.com:5002/SalPurcHead/PreliminaryInvoicesIndex',
  );

  static final Uri customersSuppliersTransactions = Uri.parse(
    'https://delta-icloud.com:5002/FinanshalTran?CustSuppType=1',
  );
}
