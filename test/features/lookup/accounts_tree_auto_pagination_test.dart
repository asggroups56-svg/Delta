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

class _PaginatedApi implements ApiConsumer {
  final List<int> requestedPages = [];

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool? isFormData,
    Options? options,
  }) async {
    final page = int.tryParse(body?['page']?.toString() ?? '1') ?? 1;
    requestedPages.add(page);
    final firstAccountNo = page == 1 ? 1 : 101;
    final count = switch (page) {
      1 => 100,
      2 => 5,
      _ => 0,
    };

    return <String, dynamic>{
      'chartOfAccounts': List<Map<String, dynamic>>.generate(
        count,
        (index) =>
            _account(firstAccountNo + index, 'حساب ${firstAccountNo + index}'),
      ),
      'hasMore': true,
      'success': true,
      'totalRecords': 105,
    };
  }

  static Map<String, dynamic> _account(int accountNo, String name) =>
      <String, dynamic>{
        'accountNo': accountNo,
        'accountType': 0,
        'finalAccount': 3,
        'acctNature': 0,
        'accountLevel': 1,
        'accountName': name,
        'eaccountName': name,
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

void main() {
  testWidgets('loads another account page when scrolling to the tree end', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final api = _PaginatedApi();
    sl.registerSingleton<LookupRepo>(LookupRepoImpl(api));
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
                  body: ListView(
                    children: [
                      const AccountsTreeSection(pageSize: 100),
                      const SizedBox(height: 1000),
                    ],
                  ),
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
    expect(api.requestedPages, [1]);

    await tester.ensureVisible(find.text('حساب 100').first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(api.requestedPages, [1, 2, 3]);
    expect(find.text('حساب 105').first, findsOneWidget);
  });
}
