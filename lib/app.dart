import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/app_size/adaptive_screen_util.dart';
import 'core/auth/session_manager.dart';
import 'core/routes/app_routers_import.dart';
import 'core/routes/routes_name.dart';
import 'core/services/services_locator.dart';
import 'core/theme/cubit/app_theme_cubit.dart';
import 'core/theme/style.dart';
import 'core/theme/theme_enum.dart';

class DeltaApp extends StatefulWidget {
  const DeltaApp({super.key});

  @override
  State<DeltaApp> createState() => _DeltaAppState();
}

class _DeltaAppState extends State<DeltaApp> {
  StreamSubscription<void>? _sessionExpiredSubscription;

  @override
  void initState() {
    super.initState();
    // When the refresh token is rejected, drop the user back to the login
    // screen instead of letting every request fail with 401.
    _sessionExpiredSubscription = sl<SessionManager>().onSessionExpired.listen(
      (_) => _goToLogin(),
    );
  }

  void _goToLogin() {
    final navigator = AppRouters.navigatorKey.currentState;
    if (navigator == null) return;
    navigator.pushNamedAndRemoveUntil(RoutesName.loginScreen, (route) => false);
  }

  @override
  void dispose() {
    _sessionExpiredSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppThemeCubit, AppThemeState>(
      builder: (context, state) {
        final themeMode = context.read<AppThemeCubit>().theme == ThemeEnum.dark
            ? ThemeMode.dark
            : ThemeMode.light;
        return AdaptiveScreenUtilInit(
          builder: (context, child) {
            return MaterialApp(
              localizationsDelegates: [
                ...context.localizationDelegates,
                CountryLocalizations.delegate,
              ],
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              debugShowCheckedModeBanner: false,
              theme: appThemeData(context),
              themeMode: themeMode,
              initialRoute: RoutesName.splashScreen,
              onGenerateRoute: AppRouters.onGenerateRoute,
              navigatorKey: AppRouters.navigatorKey,
              builder: BotToastInit(),
              navigatorObservers: [BotToastNavigatorObserver()],
            );
          },
        );
      },
    );
  }
}
