import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/core/utils/in_app_web_links.dart';

void main() {
  group('InAppWebLinks', () {
    test('tax purchases opens the purchase list', () {
      expect(
        InAppWebLinks.taxPurchases.toString(),
        'https://delta-icloud.com:5002/SalPurcHead/PurchaseIndex',
      );
    });

    test('preliminary invoices opens the preliminary invoice list', () {
      expect(
        InAppWebLinks.preliminaryInvoices.toString(),
        'https://delta-icloud.com:5002/SalPurcHead/PreliminaryInvoicesIndex',
      );
    });

    test('customer/supplier transactions keeps the CustSuppType filter', () {
      expect(
        InAppWebLinks.customersSuppliersTransactions.toString(),
        'https://delta-icloud.com:5002/FinanshalTran?CustSuppType=1',
      );
    });
  });
}
