import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/core/network/api_consumer.dart';
import 'package:my_template/core/network/end_points.dart';
import 'package:my_template/features/lookup/data/repository/lookup_repo.dart';

/// Records the path/body of the last POST so the bank endpoint can be asserted
/// without touching the network.
class _RecordingApiConsumer implements ApiConsumer {
  _RecordingApiConsumer({this.response});

  final dynamic response;
  String? lastPath;
  Map<String, dynamic>? lastBody;
  Options? lastOptions;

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
    lastOptions = options;
    return response ??
        <Map<String, dynamic>>[
          <String, dynamic>{
            'BANK_CODE': 1,
            'BANK_NAME': 'الانماء',
            'BANK_NAME_ENG': 'Alinma Bank',
            'BANK_ACC_NO': 12012081.0,
          },
        ];
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError('Bank lookups must use POST.');

  @override
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) => throw UnimplementedError('Bank lookups must use POST.');

  @override
  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) => throw UnimplementedError('Bank lookups must use POST.');
}

void main() {
  group('LookupRepoImpl bank methods', () {
    test('posts the report bank lookup to BanksData/GetLight', () async {
      final api = _RecordingApiConsumer();
      final repo = LookupRepoImpl(api);

      final result = await repo.getBanksDataLight(
        languageCode: 'en',
        searchWord: 'alinma',
        page: 2,
        pageSize: 100,
      );

      expect(result.isRight(), isTrue);
      expect(api.lastPath, EndPoints.banksDataLight);
      expect(api.lastBody, <String, dynamic>{
        'idAsString': null,
        'SearchWord': 'alinma',
        'page': '2',
        'pageSize': '100',
      });
      expect(api.lastOptions?.headers?['Accept-Language'], 'en');
      result.fold((_) => fail('Expected bank data'), (banks) {
        expect(banks, hasLength(1));
        expect(banks.single.bankCode, 1);
        expect(banks.single.bankNameEng, 'Alinma Bank');
        expect(banks.single.bankAccNo, 12012081.0);
      });
    });

    test('returns an empty list when the endpoint returns no banks', () async {
      final api = _RecordingApiConsumer(response: <dynamic>[]);
      final repo = LookupRepoImpl(api);

      final result = await repo.getBanksDataLight(languageCode: 'ar');

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected an empty bank list'),
        (banks) => expect(banks, isEmpty),
      );
      expect(api.lastOptions?.headers?['Accept-Language'], 'ar');
      expect(api.lastPath, 'BanksData/GetLight');
      expect(api.lastBody, <String, dynamic>{
        'idAsString': null,
        'SearchWord': null,
        'page': '1',
        'pageSize': '3',
      });
    });

    test('posts the dashboard bank request to BanksData/Get', () async {
      final api = _RecordingApiConsumer();
      final repo = LookupRepoImpl(api);

      final result = await repo.getBanksData(languageCode: 'ar');

      expect(result.isRight(), isTrue);
      expect(api.lastPath, EndPoints.banksData);
      expect(api.lastBody, <String, dynamic>{
        'bankCode': null,
        'bankName': null,
        'page': '1',
        'pageSize': '10',
      });
      expect(api.lastOptions?.headers?['Accept-Language'], 'ar');
    });
  });
}
