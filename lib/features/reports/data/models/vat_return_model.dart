class VatReturnRequestModel {
  final int? transNo;
  final int page;
  final int pageSize;

  const VatReturnRequestModel({
    this.transNo,
    this.page = 1,
    this.pageSize = 10,
  });

  Map<String, dynamic> toJson() => {
    'TransNo': transNo,
    'page': page.toString(),
    'pageSize': pageSize.toString(),
  };
}

class VatReturnReportRequestModel {
  final int transNo;
  final String reportName;
  final String exportType;

  const VatReturnReportRequestModel({
    required this.transNo,
    this.reportName = 'AGL1000',
    this.exportType = 'pdf',
  });

  Map<String, dynamic> toJson() => {
    'TransNo': transNo,
    'ReportName': reportName,
    'ExportType': exportType,
  };
}

class VatReturnModel {
  final int? transNo;
  final DateTime? transDate;
  final DateTime? fromDate;
  final DateTime? toDate;
  final double? salesTotalVal;
  final double? purchaseTotalVal;
  final double? currentPeriodVat;
  final double? previousCorrectionVat;
  final double? previousPeriodVat;
  final double? netDueVat;
  final String? notes;

  const VatReturnModel({
    this.transNo,
    this.transDate,
    this.fromDate,
    this.toDate,
    this.salesTotalVal,
    this.purchaseTotalVal,
    this.currentPeriodVat,
    this.previousCorrectionVat,
    this.previousPeriodVat,
    this.netDueVat,
    this.notes,
  });

  factory VatReturnModel.fromJson(Map<String, dynamic> json) {
    return VatReturnModel(
      transNo: _asInt(json['transNo']),
      transDate: _asDate(json['transDate']),
      fromDate: _asDate(json['fromDate']),
      toDate: _asDate(json['toDate']),
      salesTotalVal: _asDouble(json['salesTotalVal']),
      purchaseTotalVal: _asDouble(json['purchaseTotalVal']),
      currentPeriodVat: _asDouble(json['currentPeriodVat']),
      previousCorrectionVat: _asDouble(json['previousCorrectionVat']),
      previousPeriodVat: _asDouble(json['previousPeriodVat']),
      netDueVat: _asDouble(json['netDueVat']),
      notes: json['notes'] as String?,
    );
  }
}

class VatReturnResponseModel {
  final List<VatReturnModel> vatReturns;
  final bool canAdd;
  final bool canEdit;
  final bool canDelete;
  final bool hasRecords;
  final int totalRecords;
  final int page;
  final int pageSize;
  final bool hasMoreRecords;
  final bool success;
  final String message;

  const VatReturnResponseModel({
    required this.vatReturns,
    required this.canAdd,
    required this.canEdit,
    required this.canDelete,
    required this.hasRecords,
    required this.totalRecords,
    required this.page,
    required this.pageSize,
    required this.hasMoreRecords,
    required this.success,
    required this.message,
  });

  factory VatReturnResponseModel.fromJson(Map<String, dynamic> json) {
    final rawReturns = json['vatReturns'];
    if (rawReturns is! List) {
      throw const FormatException('Invalid VAT return list in response.');
    }

    final page = _asInt(json['page']) ?? 1;
    final pageSize = _asInt(json['pageSize']) ?? 10;
    final totalRecords = _asInt(json['totalRecords']) ?? rawReturns.length;
    final hasMoreRecords =
        _asBool(json['hasMoreRecords']) ?? page * pageSize < totalRecords;

    return VatReturnResponseModel(
      vatReturns: rawReturns.map((item) {
        if (item is! Map) {
          throw const FormatException('Invalid VAT return record in response.');
        }
        return VatReturnModel.fromJson(Map<String, dynamic>.from(item));
      }).toList(),
      canAdd: _asBool(json['canAdd']) ?? false,
      canEdit: _asBool(json['canEdit']) ?? false,
      canDelete: _asBool(json['canDelete']) ?? false,
      hasRecords: _asBool(json['hasRecords']) ?? rawReturns.isNotEmpty,
      totalRecords: totalRecords,
      page: page,
      pageSize: pageSize,
      hasMoreRecords: hasMoreRecords,
      success: _asBool(json['success']) ?? false,
      message: json['message'] as String? ?? '',
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return value == null ? null : int.tryParse(value.toString());
}

double? _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return value == null ? null : double.tryParse(value.toString());
}

DateTime? _asDate(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());

bool? _asBool(dynamic value) {
  if (value is bool) return value;
  if (value == null) return null;
  if (value == 1 || value.toString().toLowerCase() == 'true') return true;
  if (value == 0 || value.toString().toLowerCase() == 'false') return false;
  return null;
}
