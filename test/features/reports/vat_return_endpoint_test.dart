import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:my_template/core/network/api_consumer.dart';
import 'package:my_template/core/network/end_points.dart';
import 'package:my_template/features/reports/data/repository/reports_repo.dart';

class _RecordingApiConsumer implements ApiConsumer {
  String? lastPath;
  Map<String, dynamic>? lastBody;
  Object? response;

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) async {
    lastPath = path;
    lastBody = body;
    if (response != null) return response;

    return <String, dynamic>{
      'vatReturns': <Map<String, dynamic>>[
        <String, dynamic>{
          'transNo': 1,
          'transDate': '2023-11-20T00:00:00',
          'fromDate': '2023-01-01T00:00:00',
          'toDate': '2023-01-31T00:00:00',
          'salesTotalVal': 1250.5,
          'purchaseTotalVal': 750.25,
          'currentPeriodVat': 15.0,
          'previousCorrectionVat': 2.0,
          'previousPeriodVat': 1.0,
          'netDueVat': 18.0,
          'notes': null,
        },
      ],
      'canAdd': true,
      'canEdit': true,
      'canDelete': true,
      'hasRecords': true,
      'totalRecords': 11,
      'hasMoreRecords': null,
      'page': 1,
      'pageSize': 10,
      'success': true,
      'message': 'OK',
    };
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError('VAT returns must use POST.');

  @override
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) => throw UnimplementedError('VAT returns must use POST.');

  @override
  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) => throw UnimplementedError('VAT returns must use POST.');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path,
      );

  test(
    'posts the requested VAT return payload and parses the response',
    () async {
      final api = _RecordingApiConsumer();
      final repo = ReportsRepoImpl(api);

      final result = await repo.getVatReturns();

      expect(api.lastPath, EndPoints.vatReturnGet);
      expect(api.lastPath, 'VatReturn/Get');
      expect(api.lastBody, <String, dynamic>{
        'TransNo': null,
        'page': '1',
        'pageSize': '10',
      });

      expect(result.isRight(), isTrue);
      final response = result.fold(
        (failure) => throw StateError(failure.errMessage),
        (value) => value,
      );
      expect(response.vatReturns, hasLength(1));
      expect(response.vatReturns.single.transNo, 1);
      expect(response.vatReturns.single.salesTotalVal, 1250.5);
      expect(response.vatReturns.single.netDueVat, 18.0);
      expect(response.hasMoreRecords, isTrue);
      expect(response.success, isTrue);
    },
  );

  test('requests a PDF report for the selected VAT return', () async {
    final api = _RecordingApiConsumer()
      ..response = Uint8List.fromList([37, 80, 68, 70]);
    final repo = ReportsRepoImpl(api);

    final result = await repo.getVatReturnReport(transNo: 1);

    expect(api.lastPath, EndPoints.vatReturnReport);
    expect(api.lastPath, 'Report/VatReturnReport');
    expect(api.lastBody, <String, dynamic>{
      'TransNo': 1,
      'ReportName': 'AGL1000',
      'ExportType': 'pdf',
    });

    final file = result.fold(
      (failure) => throw StateError(failure.errMessage),
      (value) => value,
    );
    addTearDown(() async {
      if (await file.exists()) await file.delete();
    });
    expect(await file.readAsBytes(), [37, 80, 68, 70]);
  });
}
