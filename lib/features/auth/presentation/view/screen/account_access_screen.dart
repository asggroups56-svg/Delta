import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/navigator_methods.dart';
import 'package:my_template/features/auth/data/model/workspace_module.dart';
import 'package:my_template/features/auth/presentation/view/screen/widget/auth_header_widget.dart';
import 'package:my_template/features/auth/presentation/view/screen/widget/auth_colors.dart';

/// Pre-login page where the user chooses the business section to open.
class AccountAccessScreen extends StatefulWidget {
  const AccountAccessScreen({super.key});

  @override
  State<AccountAccessScreen> createState() => _AccountAccessScreenState();
}

class _AccountAccessScreenState extends State<AccountAccessScreen> {
  String? _selectedModuleId;
  String? _moduleError;
  bool _isSubmitting = false;

  bool get _isArabic => context.locale.languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    final saved = CacheHelper.sharedPreferences.getString(
      CacheHelper.selectedModuleKey,
    );
    final savedModule = workspaceModuleById(saved);
    _selectedModuleId = (savedModule != null && savedModule.isEnabled)
        ? savedModule.id
        : workspaceModules.firstWhere((m) => m.isEnabled).id;
  }

  Future<void> _continueToLogin() async {
    if (_isSubmitting) return;
    if (_selectedModuleId == null) {
      setState(() {
        _moduleError = AppLocaleKey.workspaceChooseError.tr();
      });
      return;
    }
    setState(() => _isSubmitting = true);
    await CacheHelper().saveData(
      key: CacheHelper.onboardingSeenKey,
      value: true,
    );
    await CacheHelper().saveData(
      key: CacheHelper.selectedModuleKey,
      value: _selectedModuleId!,
    );
    if (!mounted) return;
    NavigatorMethods.pushReplacementNamed(context, RoutesName.loginScreen);
  }

  void _selectModule(WorkspaceModule module) {
    if (!module.isEnabled) return;
    setState(() {
      _selectedModuleId = module.id;
      _moduleError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AuthColors.dark(context);
    final overlayStyle = (isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AuthColors.surface(context),
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: AuthColors.background(context),
        body: Column(
          children: [
            AuthHeader(
              title: AppLocaleKey.workspaceTitle.tr(),
              subtitle: AppLocaleKey.workspaceSubtitle.tr(),
              showLanguage: false,
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  child: Column(
                    children: [
                      _buildSectionHeading(),
                      const SizedBox(height: 15),
                      for (var i = 0; i < workspaceModules.length; i++) ...[
                        if (i > 0) const SizedBox(height: 11),
                        _buildModuleCard(workspaceModules[i]),
                      ],
                      if (_moduleError != null) ...[
                        const SizedBox(height: 10),
                        _buildError(_moduleError!),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomAction(),
      ),
    );
  }

  Widget _buildSectionHeading() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocaleKey.workspaceChooseTitle.tr(),
                style: TextStyle(
                  color: AuthColors.text(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppLocaleKey.workspaceChooseSubtitle.tr(),
                style: TextStyle(
                  color: AuthColors.muted(context),
                  fontSize: 10,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          height: 22,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AuthColors.surface(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AuthColors.border(context)),
          ),
          child: Text(
            AppLocaleKey.workspaceSectionsCount.tr(
              namedArgs: {'count': '${workspaceModules.length}'},
            ),
            style: TextStyle(
              color: AuthColors.muted(context),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModuleCard(WorkspaceModule module) {
    final enabled = module.isEnabled;
    final selected = enabled && _selectedModuleId == module.id;
    return Semantics(
      button: enabled,
      enabled: enabled,
      selected: selected,
      label: module.title(_isArabic),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: InkWell(
          onTap: enabled ? () => _selectModule(module) : null,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 73),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? AuthColors.surfaceAlt(context)
                  : AuthColors.surface(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? AuthColors.accent(context)
                    : AuthColors.border(context),
              ),
            ),
            child: Row(
              // Keep the selection affordance on the left and the module icon
              // on the right in both language directions.
              textDirection: ui.TextDirection.ltr,
              children: [
                if (enabled)
                  _SelectionMark(selected: selected)
                else
                  _SoonHintBadge(isArabic: _isArabic),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.title(_isArabic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AuthColors.text(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        module.description(_isArabic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AuthColors.muted(context),
                          fontSize: 10,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: module.color.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: module.color.withValues(alpha: 0.65),
                    ),
                  ),
                  child: Icon(module.icon, color: module.color, size: 23),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AuthColors.dangerSurface(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AuthColors.dangerBorder(context)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: AuthColors.danger(context),
              size: 16,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AuthColors.danger(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomAction() {
    final selected =
        workspaceModuleById(_selectedModuleId) ?? workspaceModules.first;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
      decoration: BoxDecoration(
        color: AuthColors.surface(context),
        border: Border(top: BorderSide(color: AuthColors.border(context))),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isSubmitting ? null : _continueToLogin,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            minimumSize: const Size.fromHeight(48),
            backgroundColor: AuthColors.button(context),
            disabledBackgroundColor: AuthColors.button(
              context,
            ).withValues(alpha: 0.55),
            foregroundColor: AuthColors.buttonText(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          child: _isSubmitting
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: AuthColors.buttonText(context),
                    strokeWidth: 2,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        AppLocaleKey.workspaceContinue.tr(
                          namedArgs: {'module': selected.title(_isArabic)},
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AuthColors.buttonText(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: AuthColors.buttonText(context),
                      size: 19,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _SelectionMark extends StatelessWidget {
  final bool selected;

  const _SelectionMark({required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AuthColors.button(context) : Colors.transparent,
        border: Border.all(
          color: selected
              ? AuthColors.button(context)
              : AuthColors.border(context),
          width: 1.5,
        ),
      ),
      child: selected
          ? Icon(
              Icons.check_rounded,
              size: 14,
              color: AuthColors.buttonText(context),
            )
          : null,
    );
  }
}

class _SoonHintBadge extends StatelessWidget {
  final bool isArabic;

  const _SoonHintBadge({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AuthColors.surfaceAlt(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AuthColors.border(context)),
      ),
      child: Text(
        isArabic ? 'قريباً' : 'Soon',
        style: TextStyle(
          color: AuthColors.muted(context),
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
