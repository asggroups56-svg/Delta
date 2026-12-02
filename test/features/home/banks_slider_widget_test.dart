import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/core/theme/cubit/app_theme_cubit.dart';
import 'package:my_template/features/home/data/models/banks_data_model.dart';
import 'package:my_template/features/home/presentation/view/widget/banks_slider_widget.dart';

void main() {
  testWidgets('tapping a bank calls the selection callback', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    BANKSDATAModel? selectedBank;
    const bank = BANKSDATAModel(
      bankCode: 1,
      bankName: 'Test Bank',
      bankAccNo: 110102,
    );

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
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
                  body: SizedBox(
                    height: 60,
                    child: BanksSliderWidget(
                      banks: const [bank],
                      onBankTap: (value) => selectedBank = value,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Test Bank').first);

    expect(selectedBank, bank);
  });
}
