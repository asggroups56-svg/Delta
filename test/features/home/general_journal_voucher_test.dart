import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/core/theme/cubit/app_theme_cubit.dart';
import 'package:my_template/features/home/presentation/view/widget/general_journal_card_widget.dart';
import 'package:my_template/features/reports/presentation/view/screen/general_journal_webview_screen.dart';

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      const {};
}

Widget _app({required Widget home, Locale locale = const Locale('ar')}) {
  return EasyLocalization(
    supportedLocales: const [Locale('ar'), Locale('en')],
    path: 'i18n',
    assetLoader: const _TestAssetLoader(),
    fallbackLocale: const Locale('ar'),
    startLocale: locale,
    child: BlocProvider<AppThemeCubit>(
      create: (_) => AppThemeCubit(),
      child: ScreenUtilInit(
        designSize: const Size(390, 800),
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
  test('general journal url targets the voucher editor', () {
    expect(
      GeneralJournalWebViewScreen.buildVoucherUri().toString(),
      'https://delta-icloud.com:5002/Voucher/Edit?withApproval=false',
    );
  });

  testWidgets('card shows the Arabic title and fires onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        home: Scaffold(body: GeneralJournalCardWidget(onTap: () => taps++)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('اليومية العامة'), findsOneWidget);
    expect(find.text('تحرير السندات والقيود داخل التطبيق'), findsOneWidget);

    await tester.tap(find.byType(GeneralJournalCardWidget));
    expect(taps, 1);
  });

  testWidgets('card switches to English', (tester) async {
    await tester.pumpWidget(
      _app(
        locale: const Locale('en'),
        home: Scaffold(body: GeneralJournalCardWidget(onTap: () {})),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('General Journal'), findsOneWidget);
    expect(
      find.text('Edit vouchers and entries inside the app'),
      findsOneWidget,
    );
  });
}
