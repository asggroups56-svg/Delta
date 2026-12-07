import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/core/network/api_consumer.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/cubit/app_theme_cubit.dart';
import 'package:my_template/features/lookup/data/repository/lookup_repo.dart';
import 'package:my_template/features/lookup/presentation/widgets/accounts_tree_section.dart';
import 'package:my_template/features/lookup/presentation/widgets/assistant_codes_tree_section.dart';
import 'package:my_template/features/lookup/presentation/widgets/cost_centers_tree_section.dart';

class _TreesApi implements ApiConsumer {
  int requests = 0;

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) async {
    requests++;
    return <String, dynamic>{
      'chartOfAccounts': <Map<String, dynamic>>[
        _account(1, 1, 'الأصول', null),
        _account(11, 2, 'الأصول المتداولة', 1),
        _account(1101, 3, 'النقدية بالصندوق', 11),
      ],
      'assistantCodes': <Map<String, dynamic>>[
        <String, dynamic>{
          'assCode': 100,
          'assName': 'مصروفات تشغيلية',
          'assParent': null,
          'accountLevel': 1,
        },
        <String, dynamic>{
          'assCode': 101,
          'assName': 'إيجار المقر',
          'assParent': 100,
          'accountLevel': 2,
        },
      ],
      'costCenters': <Map<String, dynamic>>[
        <String, dynamic>{
          'costCenterNo': 1,
          'centerName': 'مركز التكلفة الرئيسي',
          'centerParent': null,
          'centerLevel': 1,
        },
        <String, dynamic>{
          'costCenterNo': 11,
          'centerName': 'مركز المشاريع',
          'centerParent': 1,
          'centerLevel': 2,
        },
      ],
      'hasMore': false,
      'success': true,
      'totalRecords': 3,
    };
  }

  static Map<String, dynamic> _account(
    int no,
    int level,
    String name,
    int? parent,
  ) => <String, dynamic>{
    'accountNo': no,
    'accountType': 0,
    'finalAccount': 3,
    'acctNature': 0,
    'accountLevel': level,
    'accountName': name,
    'eaccountName': name,
    'accountParent': parent,
  };

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError();
  @override
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) => throw UnimplementedError();
  @override
  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) => throw UnimplementedError();
}

Widget _host(Widget content) {
  return EasyLocalization(
    supportedLocales: const [Locale('ar')],
    path: 'i18n',
    fallbackLocale: const Locale('ar'),
    startLocale: const Locale('ar'),
    child: BlocProvider<AppThemeCubit>(
      create: (_) => AppThemeCubit(),
      child: ScreenUtilInit(
        designSize: const Size(390, 1000),
        builder: (context, child) => Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: Scaffold(body: ListView(children: [content])),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('accounting trees start collapsed and open lazily', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final api = _TreesApi();
    sl.registerSingleton<LookupRepo>(LookupRepoImpl(api));
    addTearDown(sl.reset);

    await tester.pumpWidget(
      _host(
        Column(
          children: const [
            AccountsTreeSection(initiallyOpen: false, autoLoad: false),
            CostCentersTreeSection(initiallyOpen: false, autoLoad: false),
            AssistantCodesTreeSection(initiallyOpen: false, autoLoad: false),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    // Every tree is folded and nothing has been fetched yet.
    expect(find.text('اضغط لعرض الشجرة'), findsNWidgets(3));
    expect(find.text('الأصول'), findsNothing);
    expect(find.text('مركز التكلفة الرئيسي'), findsNothing);
    expect(find.text('مصروفات تشغيلية'), findsNothing);
    expect(api.requests, 0);

    // Opening the accounts tree loads it and reveals only the top level.
    await tester.tap(find.text('شجرة الحسابات'));
    await tester.pumpAndSettle();
    expect(api.requests, 1);
    expect(find.text('الأصول'), findsWidgets);
    expect(find.text('الأصول المتداولة'), findsNothing);

    // Cost centers load on demand as well.
    await tester.ensureVisible(find.text('شجرة مراكز التكلفة'));
    await tester.tap(find.text('شجرة مراكز التكلفة'));
    await tester.pumpAndSettle();
    expect(api.requests, 2);
    expect(find.text('مركز التكلفة الرئيسي'), findsOneWidget);
    expect(find.text('مركز المشاريع'), findsNothing);

    // Assistant codes keep their branches folded after loading.
    await tester.ensureVisible(find.text('شجرة الحسابات المساعدة'));
    await tester.tap(find.text('شجرة الحسابات المساعدة'));
    await tester.pumpAndSettle();
    expect(api.requests, 3);
    expect(find.text('مصروفات تشغيلية'), findsOneWidget);
    expect(find.text('إيجار المقر'), findsNothing);
  });
}
