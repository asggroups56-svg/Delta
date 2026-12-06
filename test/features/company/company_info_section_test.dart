import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/core/error/failures.dart';
import 'package:my_template/core/theme/cubit/app_theme_cubit.dart';
import 'package:my_template/features/company/data/models/company_model.dart';
import 'package:my_template/features/company/data/repository/company_repo.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_cubit.dart';
import 'package:my_template/features/company/presentation/view/screen/company_profile_screen.dart';
import 'package:my_template/features/company/presentation/view/widget/company_info_section.dart';

class _FakeCompanyRepo implements CompanyRepo {
  _FakeCompanyRepo(this.company);

  final CompanyModel company;

  @override
  Future<Either<Failure, CompanyResponse>> getCompany({
    String deltaconfig = '1',
    required String languageCode,
  }) async => Right(CompanyResponse(companies: [company]));
}

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      const {};
}

CompanyModel _company() => CompanyModel(
  deltaconfig: '1',
  companyName: 'شركة النظم التطبيقية',
  companyEname: 'Applied Systems',
  fiscalYearBegin: DateTime(2026, 1, 1),
  fiscalYearEnd: DateTime(2026, 12, 31),
  currency: 'ريال سعودي',
  currencyFraction: 'هللة',
  vouichCurrCntr: 4,
  jrlUpdate: 1,
  taxNew: 15,
  taxVal: 5,
);

Widget _app({required Widget home}) {
  return EasyLocalization(
    supportedLocales: const [Locale('ar')],
    path: 'i18n',
    assetLoader: const _TestAssetLoader(),
    fallbackLocale: const Locale('ar'),
    startLocale: const Locale('ar'),
    child: BlocProvider<AppThemeCubit>(
      create: (_) => AppThemeCubit(),
      child: ScreenUtilInit(
        designSize: const Size(390, 1200),
        builder: (context, child) => Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: home,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('info section starts closed and toggles on tap', (tester) async {
    await tester.pumpWidget(
      _app(
        home: const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: CompanyInfoSection(
              icon: Icons.calendar_month_rounded,
              color: Colors.indigo,
              title: 'السنة المالية',
              rows: [Text('بداية السنة')],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('السنة المالية'), findsOneWidget);
    expect(find.text('بداية السنة'), findsNothing);

    await tester.tap(find.text('السنة المالية'));
    await tester.pumpAndSettle();
    expect(find.text('بداية السنة'), findsOneWidget);

    await tester.tap(find.text('السنة المالية'));
    await tester.pumpAndSettle();
    expect(find.text('بداية السنة'), findsNothing);
  });

  testWidgets('every company page section starts collapsed', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        home: BlocProvider(
          create: (_) => CompanyCubit(_FakeCompanyRepo(_company())),
          child: const CompanyProfileScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    // Every section is rendered as a collapsible card.
    expect(find.byType(CompanyInfoSection), findsNWidgets(6));

    // Their contents stay hidden until the header is tapped.
    expect(find.textContaining('بداية السنة المالية'), findsNothing);

    final fiscal = find.widgetWithText(CompanyInfoSection, 'السنة المالية');
    final fiscalHeader = find.descendant(
      of: fiscal,
      matching: find.text('السنة المالية'),
    );
    expect(fiscal, findsOneWidget);

    await tester.tap(fiscalHeader);
    await tester.pumpAndSettle();
    expect(find.textContaining('بداية السنة المالية'), findsOneWidget);

    await tester.tap(fiscalHeader);
    await tester.pumpAndSettle();
    expect(find.textContaining('بداية السنة المالية'), findsNothing);
  });
}
