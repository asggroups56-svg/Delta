import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/features/reports/data/models/general_ledger_posting_report_request_model.dart';

void main() {
  test('serializes the bank account summary report request', () {
    const request = GeneralLedgerPostingReportRequestModel(
      fromAccountNo: 110102,
      toAccountNo: 110102,
      reportName: 'AGL021CLP',
      reportPageType: 5,
    );

    expect(request.toJson(), <String, dynamic>{
      'FromAccountNo': 110102,
      'ToAccountNo': 110102,
      'FromCurrencyCode': null,
      'ToCurrencyCode': null,
      'SearchGroup': null,
      'FromANALYTICAL': null,
      'ToANALYTICAL': null,
      'FromANALYTICAL1': null,
      'ToANALYTICAL1': null,
      'FromSUBVOUCHER': null,
      'ToSUBVOUCHER': null,
      'FromASSCODE': null,
      'ToASSCODE': null,
      'FromSUBDESCID': null,
      'ToSUBDESCID': null,
      'FromDate': null,
      'ToDate': null,
      'AccountsWithZeroBalances': false,
      'LedgerReportType': 1,
      'reportPageType': 5,
      'ReportName': 'AGL021CLP',
      'ExportType': 'pdf',
    });
  });

  test('formats report dates as yyyy-MM-dd', () {
    final request = GeneralLedgerPostingReportRequestModel(
      fromDate: DateTime(2026, 12, 2),
      toDate: DateTime(2026, 12, 31),
    );

    expect(request.toJson()['FromDate'], '2026-12-02');
    expect(request.toJson()['ToDate'], '2026-12-31');
  });
}
