class GeneralLedgerPostingReportRequestModel {
  final int? fromAccountNo;
  final int? toAccountNo;
  final String? fromCurrencyCode;
  final String? toCurrencyCode;
  final int? searchGroup;
  final int? fromAnalytical;
  final int? toAnalytical;
  final int? fromAnalytical1;
  final int? toAnalytical1;
  final int? fromSubVoucher;
  final int? toSubVoucher;
  final int? fromAssCode;
  final int? toAssCode;
  final int? fromSubDescId;
  final int? toSubDescId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool accountsWithZeroBalances;
  final int ledgerReportType;
  final int reportPageType;
  final String? reportName;
  final String exportType;

  const GeneralLedgerPostingReportRequestModel({
    this.fromAccountNo,
    this.toAccountNo,
    this.fromCurrencyCode,
    this.toCurrencyCode,
    this.searchGroup,
    this.fromAnalytical,
    this.toAnalytical,
    this.fromAnalytical1,
    this.toAnalytical1,
    this.fromSubVoucher,
    this.toSubVoucher,
    this.fromAssCode,
    this.toAssCode,
    this.fromSubDescId,
    this.toSubDescId,
    this.fromDate,
    this.toDate,
    this.accountsWithZeroBalances = false,
    this.ledgerReportType = 1,
    this.reportPageType = 5,
    this.reportName,
    this.exportType = 'pdf',
  });

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String get _defaultReportName => switch (ledgerReportType) {
    2 => 'AGL023CLP',
    3 => 'AGL025LP',
    _ => 'AGL021CLP',
  };

  Map<String, dynamic> toJson() => {
    'FromAccountNo': fromAccountNo,
    'ToAccountNo': toAccountNo,
    'FromCurrencyCode': fromCurrencyCode,
    'ToCurrencyCode': toCurrencyCode,
    'SearchGroup': searchGroup,
    'FromANALYTICAL': fromAnalytical,
    'ToANALYTICAL': toAnalytical,
    'FromANALYTICAL1': fromAnalytical1,
    'ToANALYTICAL1': toAnalytical1,
    'FromSUBVOUCHER': fromSubVoucher,
    'ToSUBVOUCHER': toSubVoucher,
    'FromASSCODE': fromAssCode,
    'ToASSCODE': toAssCode,
    'FromSUBDESCID': fromSubDescId,
    'ToSUBDESCID': toSubDescId,
    'FromDate': _formatDate(fromDate),
    'ToDate': _formatDate(toDate),
    'AccountsWithZeroBalances': accountsWithZeroBalances,
    'LedgerReportType': ledgerReportType,
    'reportPageType': reportPageType,
    'ReportName': reportName ?? _defaultReportName,
    'ExportType': exportType,
  };
}
