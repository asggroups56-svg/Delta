import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/features/reports/presentation/view/screen/cash_voucher_webview_screen.dart';

void main() {
  group('CashVoucherWebViewScreen.buildVoucherUri', () {
    test('voucherType=1 opens receipt vouchers', () {
      expect(
        CashVoucherWebViewScreen.buildVoucherUri(1).toString(),
        'https://delta-icloud.com:5002/CashVoucher/Edit'
        '?voucherType=1&withApproval=false',
      );
    });

    test('voucherType=2 opens payment vouchers', () {
      expect(
        CashVoucherWebViewScreen.buildVoucherUri(2).toString(),
        'https://delta-icloud.com:5002/CashVoucher/Edit'
        '?voucherType=2&withApproval=false',
      );
    });

    test('voucherType=3 opens taxable expenses', () {
      expect(
        CashVoucherWebViewScreen.buildVoucherUri(3).toString(),
        'https://delta-icloud.com:5002/CashVoucher/Edit'
        '?voucherType=3&withApproval=false',
      );
    });
  });

  group('CashVoucherWebViewScreen.titleFor', () {
    test('uses the requested labels', () {
      expect(
        CashVoucherWebViewScreen.titleFor(1, isArabic: false),
        'Receipt Vouchers',
      );
      expect(
        CashVoucherWebViewScreen.titleFor(2, isArabic: false),
        'Payment Vouchers',
      );
      expect(
        CashVoucherWebViewScreen.titleFor(3, isArabic: false),
        'Taxable Expenses',
      );
    });

    test('uses Arabic labels for the same vouchers', () {
      expect(
        CashVoucherWebViewScreen.titleFor(1, isArabic: true),
        'سندات القبض',
      );
      expect(
        CashVoucherWebViewScreen.titleFor(2, isArabic: true),
        'سندات الصرف',
      );
      expect(
        CashVoucherWebViewScreen.titleFor(3, isArabic: true),
        'مصروفات خاضعة للضريبة',
      );
    });
  });
}
