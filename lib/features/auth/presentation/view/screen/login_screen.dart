import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_template/core/custom_widgets/custom_toast/custom_toast.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/common_methods.dart';
import 'package:my_template/core/utils/navigator_methods.dart';
import 'package:my_template/features/auth/data/model/workspace_module.dart';
import 'package:my_template/features/auth/presentation/view/cubit/auth_cubit.dart';
import 'package:my_template/features/auth/presentation/view/screen/widget/auth_colors.dart';
import 'package:my_template/features/auth/presentation/view/screen/widget/auth_header_widget.dart';
import 'package:my_template/features/auth/presentation/view/screen/widget/login_form_panel_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    if (state.loginStatus.isSuccess) {
      CommonMethods.showToast(
        message:
            state.loginStatus.data?.message ??
            "${AppLocaleKey.loginBtn.tr()} SUCCESS",
      );
      NavigatorMethods.pushReplacementNamed(
        context,
        RoutesName.mainShellScreen,
      );
    }
    if (state.loginStatus.isFailure) {
      log(state.loginStatus.error?.toString() ?? "Login failed");
      final error = _loginErrorMessage(state);
      CommonMethods.showToast(message: error, type: ToastType.error);
    }
  }

  String _loginErrorMessage(AuthState state) {
    final message = state.loginStatus.error?.trim();
    if (message == null || message.isEmpty) {
      return AppLocaleKey.loginInvalidCredentials.tr();
    }
    return message;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthCubit>();
    final workspace = workspaceModuleById(cubit.selectedModuleId);
    final isDark = AuthColors.dark(context);
    final overlayStyle = (isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AuthColors.background(context),
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: AuthColors.background(context),
        body: BlocConsumer<AuthCubit, AuthState>(
          listener: _onAuthStateChanged,
          builder: (context, state) {
            return Column(
              children: [
                AuthHeader(
                  title: AppLocaleKey.loginWelcomeTitle.tr(),
                  subtitle: AppLocaleKey.loginSubtitle.tr(),
                  showLanguage: false,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: LoginFormPanel(
                      formKey: _formKey,
                      workspace: workspace,
                      isLoading: state.loginStatus.isLoading,
                      errorMessage: state.loginStatus.isFailure
                          ? _loginErrorMessage(state)
                          : null,
                      onSubmit: _submit,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
