import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_template/core/custom_widgets/custom_form_field/custom_form_field.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/features/auth/presentation/view/cubit/auth_cubit.dart';
import 'auth_colors.dart';

const _compactIconConstraints = BoxConstraints(minWidth: 40, minHeight: 40);

class LoginFieldLabel extends StatelessWidget {
  final String text;

  const LoginFieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: AuthColors.text(context),
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

TextStyle _fieldTextStyle(BuildContext context) => TextStyle(
  color: AuthColors.text(context),
  fontSize: 12,
  fontWeight: FontWeight.w400,
);

TextStyle _fieldErrorStyle(BuildContext context) => TextStyle(
  color: AuthColors.danger(context),
  fontSize: 10,
  fontWeight: FontWeight.w500,
);

Widget _field({required Widget child}) {
  return ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 42),
    child: child,
  );
}

class UsernameField extends StatelessWidget {
  const UsernameField({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: LoginFieldLabel(AppLocaleKey.loginUsername.tr()),
        ),
        const SizedBox(height: 6),
        _field(
          child: CustomFormField(
            controller: cubit.usernameController,
            onChanged: (_) => cubit.clearLoginError(),
            hintText: AppLocaleKey.loginUsernameHint.tr(),
            textStyle: _fieldTextStyle(context),
            hintStyle: TextStyle(color: AuthColors.hint(context), fontSize: 12),
            errorStyle: _fieldErrorStyle(context),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 10,
            ),
            prefixIconConstraints: _compactIconConstraints,
            suffixIconConstraints: _compactIconConstraints,
            prefixIcon: Icon(
              Icons.person_outline_rounded,
              color: AuthColors.accent(context),
              size: 18,
            ),
            radius: 10,
            fillColor: AuthColors.field(context),
            unFocusColor: AuthColors.border(context),
            focusColor: AuthColors.accent(context),
            validator: (value) => (value ?? '').trim().isEmpty
                ? AppLocaleKey.loginUsernameRequired.tr()
                : null,
          ),
        ),
      ],
    );
  }
}

class PasswordField extends StatelessWidget {
  const PasswordField({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            LoginFieldLabel(AppLocaleKey.loginPassword.tr()),
            Text(
              AppLocaleKey.forgotPassword.tr(),
              style: TextStyle(
                color: AuthColors.accent(context),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _field(
          child: CustomFormField(
            controller: cubit.passwordController,
            onChanged: (_) => cubit.clearLoginError(),
            hintText: AppLocaleKey.loginPasswordHint.tr(),
            textStyle: _fieldTextStyle(context),
            hintStyle: TextStyle(color: AuthColors.hint(context), fontSize: 12),
            errorStyle: _fieldErrorStyle(context),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 10,
            ),
            prefixIconConstraints: _compactIconConstraints,
            suffixIconConstraints: _compactIconConstraints,
            prefixIcon: Icon(
              Icons.lock_outline_rounded,
              color: AuthColors.accent(context),
              size: 18,
            ),
            isPassword: true,
            passwordColor: AuthColors.muted(context),
            radius: 10,
            fillColor: AuthColors.field(context),
            unFocusColor: AuthColors.border(context),
            focusColor: AuthColors.accent(context),
            validator: (value) =>
                (value ?? '').isEmpty ? AppLocaleKey.loginPasswordRequired.tr() : null,
          ),
        ),
      ],
    );
  }
}

class ConnectionNameField extends StatelessWidget {
  final bool isRequired;

  const ConnectionNameField({super.key, required this.isRequired});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            LoginFieldLabel(
              AppLocaleKey.loginConnectionName.tr() +
                  (isRequired ? '' : ' (${AppLocaleKey.loginOptional.tr()})'),
            ),
            Text(
              AppLocaleKey.loginTenantId.tr(),
              textDirection: ui.TextDirection.ltr,
              style: TextStyle(
                color: AuthColors.muted(context),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _field(
          child: CustomFormField(
            controller: cubit.connectionNameController,
            onChanged: (_) => cubit.clearLoginError(),
            hintText: AppLocaleKey.loginConnectionNameHint.tr(),
            textStyle: _fieldTextStyle(context),
            hintStyle: TextStyle(color: AuthColors.hint(context), fontSize: 12),
            errorStyle: _fieldErrorStyle(context),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 10,
            ),
            prefixIconConstraints: _compactIconConstraints,
            suffixIconConstraints: _compactIconConstraints,
            prefixIcon: Icon(
              Icons.business_rounded,
              color: AuthColors.accent(context),
              size: 18,
            ),
            radius: 10,
            fillColor: AuthColors.field(context),
            unFocusColor: AuthColors.border(context),
            focusColor: AuthColors.accent(context),
            validator: (value) {
              if ((value?.trim().isEmpty ?? true) && isRequired) {
                return AppLocaleKey.loginConnectionNameRequired.tr();
              }
              return null;
            },
          ),
        ),
      ],
    );
  }
}
