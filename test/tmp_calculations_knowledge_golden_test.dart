import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/core/network/api_consumer.dart';
import 'package:my_template/core/theme/cubit/app_theme_cubit.dart';
import 'package:my_template/core/theme/theme_enum.dart';
import 'package:my_template/features/home/data/models/home_dashboard_metrics.dart';
import 'package:my_template/features/home/data/models/income_and_expenses_chart_model.dart';
import 'package:my_template/features/home/data/models/sales_and_returns_chart_model.dart';
import 'package:my_template/features/home/data/repository/home_repo.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_cubit.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_state.dart';
import 'package:my_template/features/home/presentation/view/widget/accounting_indicators_card.dart';
import 'package:my_template/features/knowledge/presentation/view/screen/knowledge_screen.dart';

class _RealAssetLoader extends AssetLoader {
  const _RealAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    return jsonDecode(
      await rootBundle.loadString('i18n/${locale.languageCode}.json'),
    ) as Map<String, dynamic>;
  }
}

class _LightThemeCubit extends AppThemeCubit {
  @override
  ThemeEnum get theme => ThemeEnum.light;
}

class _DarkThemeCubit extends AppThemeCubit {
  @override
  ThemeEnum get theme => ThemeEnum.dark;
}

class _NoopApiConsumer implements ApiConsumer {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeHomeRepo extends HomeRepo {
  _FakeHomeRepo() : super(_NoopApiConsumer());

  @override
  Future<IncomeAndExpensesChartModel> getIncomeAndExpensesChart({
    bool forceRefresh = false,
  }) async {
    return IncomeAndExpensesChartModel(
      months: List.generate(
        12,
        (i) => MonthlyIncomeAndExpenses(
          monthNumber: i + 1,
          income: 900000 + i * 85000 + (i.isEven ? 120000 : 0),
          expenses: 640000 + i * 45000 + (i % 3 == 0 ? 90000 : 0),
        ),
      ),
    );
  }

  @override
  Future<SalesAndReturnsChartModel> getSalesAndReturnsChart({
    bool forceRefresh = false,
  }) async {
    return SalesAndReturnsChartModel(
      months: List.generate(
        12,
        (i) => MonthlySalesAndReturns(
          monthNumber: i + 1,
          sales: 1200000 + i * 95000,
          salesReturns: 60000 + i * 3000,
          netSales: 1140000 + i * 92000,
        ),
      ),
    );
  }
}

class _SeededCubit extends HomeDashboardCubit {
  _SeededCubit(HomeDashboardMetrics metrics) : super(_FakeHomeRepo()) {
    emit(HomeDashboardState(metrics: metrics));
  }
}

Widget _app({
  required Widget home,
  required Locale locale,
  required bool dark,
}) {
  return EasyLocalization(
    supportedLocales: const [Locale('ar'), Locale('en')],
    path: 'i18n',
    assetLoader: const _RealAssetLoader(),
    fallbackLocale: const Locale('ar'),
    startLocale: locale,
    child: BlocProvider<AppThemeCubit>(
      create: (_) => dark ? _DarkThemeCubit() : _LightThemeCubit(),
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => Builder(
          builder: (context) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: ThemeData(
              useMaterial3: false,
              brightness: dark ? Brightness.dark : Brightness.light,
              fontFamily: 'Tajawal',
            ),
            home: home,
          ),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Tajawal');
    for (final file in const [
      'assets/font/Tajawal-Regular.ttf',
      'assets/font/Tajawal-Medium.ttf',
      'assets/font/Tajawal-Bold.ttf',
      'assets/font/Tajawal-ExtraBold.ttf',
      'assets/font/Tajawal-Black.ttf',
    ]) {
      loader.addFont(rootBundle.load(file));
    }
    await loader.load();
  });

  testWidgets('knowledge screen arabic light', (tester) async {
    tester.view.physicalSize = const Size(390, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        locale: const Locale('ar'),
        dark: false,
        home: const KnowledgeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(KnowledgeScreen),
      matchesGoldenFile('tmp_goldens/knowledge_ar_light.png'),
    );
  });

  testWidgets('knowledge screen english dark', (tester) async {
    tester.view.physicalSize = const Size(390, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        locale: const Locale('en'),
        dark: true,
        home: const KnowledgeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(KnowledgeScreen),
      matchesGoldenFile('tmp_goldens/knowledge_en_dark.png'),
    );
  });

  testWidgets('indicators card arabic light', (tester) async {
    final repo = _FakeHomeRepo();
    final flow = await repo.getIncomeAndExpensesChart();
    final sales = await repo.getSalesAndReturnsChart();
    final metrics = HomeDashboardMetrics(
      salesMonths: sales.months,
      flowMonths: flow.months,
    );
    final cubit = _SeededCubit(metrics);

    tester.view.physicalSize = const Size(390, 460);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        locale: const Locale('ar'),
        dark: false,
        home: BlocProvider<HomeDashboardCubit>.value(
          value: cubit,
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: AccountingIndicatorsCard(onRefresh: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(AccountingIndicatorsCard),
      matchesGoldenFile('tmp_goldens/indicators_ar_light.png'),
    );
  });

  testWidgets('indicators card english dark', (tester) async {
    final repo = _FakeHomeRepo();
    final flow = await repo.getIncomeAndExpensesChart();
    final sales = await repo.getSalesAndReturnsChart();
    final metrics = HomeDashboardMetrics(
      salesMonths: sales.months,
      flowMonths: flow.months,
    );
    final cubit = _SeededCubit(metrics);

    tester.view.physicalSize = const Size(390, 460);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        locale: const Locale('en'),
        dark: true,
        home: BlocProvider<HomeDashboardCubit>.value(
          value: cubit,
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: AccountingIndicatorsCard(onRefresh: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(AccountingIndicatorsCard),
      matchesGoldenFile('tmp_goldens/indicators_en_dark.png'),
    );
  });
}
