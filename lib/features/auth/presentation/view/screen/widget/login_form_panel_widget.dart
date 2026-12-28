
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/features/auth/data/model/workspace_module.dart';
import 'package:my_template/features/auth/presentation/view/screen/widget/auth_colors.dart';
import 'package:my_template/features/auth/presentation/view/screen/widget/login_action_widget.dart';
import 'package:my_template/features/auth/presentation/view/screen/widget/login_field_label_widget.dart';

/// Mobile-first login content matching the compact Delta access screens.
class LoginFormPanel extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final WorkspaceModule? workspace;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onSubmit;

  const LoginFormPanel({
    super.key,
    required this.formKey,
    required this.workspace,
    required this.isLoading,
    this.errorMessage,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final selected = workspace ?? workspaceModules.first;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Form(
      key: formKey,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 19, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _WorkspaceSummary(workspace: selected),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
              decoration: BoxDecoration(
                color: AuthColors.surface(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AuthColors.border(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConnectionNameField(isRequired: workspace != null),
                  const SizedBox(height: 16),
                  const UsernameField(),
                  const SizedBox(height: 16),
                  const PasswordField(),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: errorMessage == null
                        ? const SizedBox.shrink(key: ValueKey('no-error'))
                        : Padding(
                            key: ValueKey(errorMessage),
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _LoginErrorBanner(message: errorMessage!),
                          ),
                  ),
                  LoginSubmitButton(
                    isLoading: isLoading,
                    onPressed: onSubmit,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const _SecureConnectionCard(),
            SizedBox(height: 24 + bottomInset),
            Text(
              AppLocaleKey.versionPoweredBy.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AuthColors.muted(context),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _LoginErrorBanner extends StatelessWidget {
  final String message;

  const _LoginErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: AuthColors.dangerSurface(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AuthColors.dangerBorder(context)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                Icons.error_outline_rounded,
                color: AuthColors.danger(context),
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: AuthColors.danger(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkspaceSummary extends StatelessWidget {
  final WorkspaceModule workspace;

  const _WorkspaceSummary({required this.workspace});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Container(
      constraints: const BoxConstraints(minHeight: 66),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AuthColors.surface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AuthColors.strongBorder(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: workspace.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: workspace.color.withValues(alpha: 0.55),
              ),
            ),
            child: Icon(workspace.icon, color: workspace.color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocaleKey.loginWorkspaceSelected.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AuthColors.muted(context),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  workspace.title(isArabic),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AuthColors.text(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const _ChangeWorkspaceButton(),
        ],
      ),
    );
  }
}

class _ChangeWorkspaceButton extends StatelessWidget {
  const _ChangeWorkspaceButton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocaleKey.loginChangeWorkspace.tr(),
      child: InkWell(
        onTap: () => Navigator.of(
          context,
        ).pushReplacementNamed(RoutesName.accountAccessScreen),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 31,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: AuthColors.surfaceAlt(context),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocaleKey.loginChange.tr(),
                style: TextStyle(
                  color: AuthColors.accent(context),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 7),
              Icon(
                Icons.grid_view_rounded,
                color: AuthColors.accent(context),
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecureConnectionCard extends StatelessWidget {
  const _SecureConnectionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: AuthColors.surface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AuthColors.border(context)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.shield_outlined,
            color: AuthColors.success(context),
            size: 17,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppLocaleKey.loginEncryptedConnection.tr(),
              style: TextStyle(color: AuthColors.muted(context), fontSize: 10),
            ),
          ),
          Text(
            'TLS 1.3',
            textDirection: ui.TextDirection.ltr,
            style: TextStyle(
              color: AuthColors.muted(context),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
