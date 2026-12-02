import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/core/network/api_consumer.dart';
import 'package:my_template/core/network/end_points.dart';
import 'package:my_template/features/lookup/data/models/cost_center_light_model.dart';
import 'package:my_template/features/lookup/data/repository/lookup_repo.dart';

/// Records the last POST so the cost-center-tree request can be asserted
/// without touching the network.
class _RecordingApiConsumer implements ApiConsumer {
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

    return <String, dynamic>{
      'costCenters': <Map<String, dynamic>>[],
      'hasMore': false,
      'success': true,
      'message': '',
      'totalRecords': 0,
    };
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError('Cost center lookups must use POST.');

  @override
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) => throw UnimplementedError('Cost center lookups must use POST.');

  @override
  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) => throw UnimplementedError('Cost center lookups must use POST.');
}

Map<String, dynamic> _center({
  required int costCenterNo,
  required String centerName,
  int? centerParent,
  int? centerType,
  int? centerKind,
  int? centerLevel,
}) {
  return <String, dynamic>{
    'costCenterNo': costCenterNo,
    'centerName': centerName,
    'centerParent': centerParent,
    'centerType': centerType,
    'centerKind': centerKind,
    'centerLevel': centerLevel,
  };
}

void main() {
  group('LookupRepoImpl.getCostCentersTree', () {
    test('posts the tree query to CostCenter/Get', () async {
      final api = _RecordingApiConsumer();
      final repo = LookupRepoImpl(api);

      final result = await repo.getCostCentersTree(languageCode: 'ar');

      expect(result.isRight(), isTrue);
      expect(api.lastPath, EndPoints.costCenterLight);
      expect(api.lastPath, 'CostCenter/Get');
      expect(api.lastBody, <String, dynamic>{
        'CostCenterNo': null,
        'CenterName': null,
        'CenterType': null,
        'CenterLevel': null,
        'CenterKind': 0,
        'SearchWord': null,
        'page': '1',
        'pageSize': '10',
      });
      expect(api.lastOptions?.headers?['Accept-Language'], 'ar');
    });

    test('forwards the center filters, search and paging values', () async {
      final api = _RecordingApiConsumer();
      final repo = LookupRepoImpl(api);

      await repo.getCostCentersTree(
        languageCode: 'en',
        costCenterNo: 120,
        centerName: 'Projects',
        centerType: 1,
        centerLevel: 2,
        centerKind: 3,
        page: 2,
        pageSize: 25,
      );

      expect(api.lastPath, 'CostCenter/Get');
      expect(api.lastBody, <String, dynamic>{
        'CostCenterNo': 120,
        'CenterName': 'Projects',
        'CenterType': 1,
        'CenterLevel': 2,
        'CenterKind': 3,
        'SearchWord': null,
        'page': '2',
        'pageSize': '25',
      });
      expect(api.lastOptions?.headers?['Accept-Language'], 'en');
    });
  });

  group('CostCentersTreeResponse', () {
    test('parses center fields and builds the parent/child tree', () {
      final response = CostCentersTreeResponse.fromJson(<String, dynamic>{
        'costCenters': <Map<String, dynamic>>[
          _center(
            costCenterNo: 1,
            centerName: 'Main',
            centerType: 1,
            centerKind: 0,
            centerLevel: 1,
          ),
          _center(
            costCenterNo: 11,
            centerName: 'Projects',
            centerParent: 1,
            centerType: 1,
            centerKind: 0,
            centerLevel: 2,
          ),
          _center(
            costCenterNo: 12,
            centerName: 'Administration',
            centerParent: 1,
            centerType: 2,
            centerKind: 0,
            centerLevel: 2,
          ),
          _center(
            costCenterNo: 2,
            centerName: 'Branches',
            centerType: 2,
            centerKind: 1,
            centerLevel: 1,
          ),
        ],
        'hasMore': true,
        'success': true,
        'message': 'تم تحميل مراكز التكلفة بنجاح',
        'totalRecords': 4,
      });

      expect(response.success, isTrue);
      expect(response.hasMore, isTrue);
      expect(response.totalRecords, 4);
      expect(response.centers, hasLength(4));
      expect(response.forest, hasLength(2));

      final main = response.forest.first;
      expect(main.center.costCenterNo, 1);
      expect(main.children.map((node) => node.center.costCenterNo), <int>[
        11,
        12,
      ]);

      final projects = response.centers.firstWhere(
        (center) => center.costCenterNo == 11,
      );
      expect(projects.centerParent, 1);
      expect(projects.centerType, 1);
      expect(projects.centerKind, 0);
      expect(projects.centerLevel, 2);
    });

    test('sorts siblings and keeps orphaned rows as roots', () {
      final forest = buildCostCentersForest(<CostCenterLightModel>[
        CostCenterLightModel.fromJson(
          _center(
            costCenterNo: 13,
            centerName: 'Child B',
            centerParent: 1,
            centerLevel: 2,
          ),
        ),
        CostCenterLightModel.fromJson(
          _center(costCenterNo: 1, centerName: 'Root', centerLevel: 1),
        ),
        CostCenterLightModel.fromJson(
          _center(
            costCenterNo: 11,
            centerName: 'Child A',
            centerParent: 1,
            centerLevel: 2,
          ),
        ),
        // Parent 99 is not in the response (filtered page) -> root.
        CostCenterLightModel.fromJson(
          _center(
            costCenterNo: 991,
            centerName: 'Filtered child',
            centerParent: 99,
            centerLevel: 3,
          ),
        ),
      ]);

      expect(forest.map((node) => node.center.costCenterNo), <int>[1, 991]);
      expect(
        forest.first.children.map((node) => node.center.costCenterNo),
        <int>[11, 13],
      );
    });

    test('tolerates alternate list keys and an empty payload', () {
      final response = CostCentersTreeResponse.fromJson(<String, dynamic>{
        'centers': <Map<String, dynamic>>[
          _center(costCenterNo: 5, centerName: 'Sales', centerLevel: 1),
        ],
        'hasMore': false,
        'success': true,
        'message': '',
        'totalRecords': 1,
      });
      final empty = CostCentersTreeResponse.fromJson(<String, dynamic>{});

      expect(response.forest.single.center.costCenterNo, 5);
      expect(empty.centers, isEmpty);
      expect(empty.forest, isEmpty);
      expect(empty.totalRecords, 0);
    });
  });
}
