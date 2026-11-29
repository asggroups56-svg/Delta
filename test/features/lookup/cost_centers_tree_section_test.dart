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
import 'package:my_template/features/lookup/presentation/widgets/cost_centers_tree_section.dart';

class _CostCenterApi implements ApiConsumer {
  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) async {
    return <String, dynamic>{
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
      'totalRecords': 2,
    };
  }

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

void main() {
  testWidgets('renders the cost center tree with its label', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    sl.registerSingleton<LookupRepo>(LookupRepoImpl(_CostCenterApi()));
    addTearDown(sl.reset);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar')],
        path: 'i18n',
        fallbackLocale: const Locale('ar'),
        startLocale: const Locale('ar'),
        child: BlocProvider<AppThemeCubit>(
          create: (_) => AppThemeCubit(),
          child: ScreenUtilInit(
            designSize: const Size(390, 800),
            builder: (context, child) => Builder(
              builder: (context) => MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: Scaffold(
                  body: ListView(children: const [CostCentersTreeSection()]),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('شجرة مراكز التكلفة'), findsOneWidget);
    expect(find.text('مركز التكلفة الرئيسي'), findsOneWidget);
    expect(find.text('مركز المشاريع'), findsOneWidget);

    // Collapsing the root hides its child.
    await tester.tap(find.text('مركز التكلفة الرئيسي'));
    await tester.pumpAndSettle();
    expect(find.text('مركز المشاريع'), findsNothing);
  });
}
