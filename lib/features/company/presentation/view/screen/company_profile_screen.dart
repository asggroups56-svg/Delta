import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/cubit/app_theme_cubit.dart';
import 'package:my_template/core/theme/theme_enum.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/navigator_methods.dart';
import 'package:my_template/features/auth/presentation/view/cubit/auth_cubit.dart';
import 'package:my_template/features/company/data/models/company_profile_data.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_profile_cubit.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_profile_state.dart';
import 'package:my_template/features/company/presentation/view/widget/company_detail_row.dart';
import 'package:my_template/features/company/presentation/view/widget/company_identity_card.dart';
import 'package:my_template/features/company/presentation/view/widget/company_stat_card.dart';
/// Dark-themed Company Profile screen (identity, stats and expandable legal
/// and settings sections).
class CompanyProfileScreen extends StatefulWidget {
  final VoidCallback? onToggleLanguage;
  const CompanyProfileScreen({super.key, this.onToggleLanguage});
  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}
class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  Future<void> _toggleLanguage() async {
    if (widget.onToggleLanguage != null) {
      widget.onToggleLanguage!();
      return;
    }
    final next = context.locale.languageCode == 'ar' ? 'en' : 'ar';
    await context.setLocale(Locale(next));
    if (mounted) setState(() {});
  }
 
  @override
  Widget build(BuildContext context) {
    return BlocProvider<CompanyProfileCubit>(
      create: (_) => CompanyProfileCubit(),
      child: _CompanyProfileView(onToggleLanguage: _toggleLanguage),
    );
  }
}

class _CompanyProfileView extends StatefulWidget {
  final VoidCallback onToggleLanguage;

  const _CompanyProfileView({required this.onToggleLanguage});

  @override
  State<_CompanyProfileView> createState() => _CompanyProfileViewState();
}

class _CompanyProfileViewState extends State<_CompanyProfileView> {
  static const String _fiscalKey = 'fiscal';
  static const String _journalKey = 'journal';
  static const String _addressKey = 'address';
  static const String _taxKey = 'tax';
  static const String _settingsKey = 'settings';

  final Set<String> _expanded = <String>{};

  void _toggle(String key) {
    setState(() {
      if (!_expanded.add(key)) _expanded.remove(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompanyProfileCubit, CompanyProfileState>(
      builder: (context, state) {
        final data = state.data;
        final cubit = context.read<CompanyProfileCubit>();

        return Scaffold(
          backgroundColor: AppColor.erpBackground(context),
          body: Column(
            children: [
              AppHeader(
                icon: Icons.apartment_rounded,
                title: AppLocaleKey.erpCompanyProfileTitle.tr(),
                subtitle: AppLocaleKey.erpCompanyProfileSubtitle.tr(),
                actions: [
                  if (Navigator.of(context).canPop())
                    ErpActionButton(
                      icon: Icons.arrow_forward_ios_rounded,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                ],
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColor.erpPrimary(context),
                  backgroundColor: AppColor.erpCard(context),
                  onRefresh: cubit.refresh,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                       CompanyIdentityCard(data: data),
                        Gap(12.h),
                        Row(
                          children: [
                            Expanded(
                              child: CompanyStatCard(
                                icon: Icons.calendar_month_rounded,
                                accent: AppColor.erpPurple(context),
                                value: data.fiscalYear,
                                subValue: AppLocaleKey.erpStatFiscalYearEnds.tr(
                                  namedArgs: {'date': data.fiscalYearEnd},
                                ),
                                label: AppLocaleKey.erpStatFiscalYear.tr(),
                              ),
                            ),
                            Gap(8.w),
                            Expanded(
                              child: CompanyStatCard(
                                icon: Icons.monetization_on_outlined,
                                accent: AppColor.erpPrimary(context),
                                value: data.currencyKey.tr(),
                                subValue: data.currencyFractionKey.tr(),
                                label: AppLocaleKey.erpStatCurrency.tr(),
                              ),
                            ),
                            Gap(8.w),
                            Expanded(
                              child: CompanyStatCard(
                                icon: Icons.percent_rounded,
                                accent: AppColor.erpAmber(context),
                                value: data.taxRate,
                                subValue: AppLocaleKey.erpStatTaxPrevious.tr(
                                  namedArgs: {'value': data.previousTaxRate},
                                ),
                                label: AppLocaleKey.erpStatTaxRate.tr(),
                              ),
                            ),
                          ],
                        ),
                        Gap(14.h),
                        ExpandableCard(
                          icon: Icons.calendar_month_rounded,
                          accent: AppColor.erpPurple(context),
                          title: AppLocaleKey.erpSectionFiscalYear.tr(),
                          expanded: _expanded.contains(_fiscalKey),
                          onToggle: () => _toggle(_fiscalKey),
                          child: _detailRows(_fiscalRows(data)),
                        ),
                        Gap(10.h),
                        ExpandableCard(
                          icon: Icons.menu_book_rounded,
                          accent: AppColor.erpPrimary(context),
                          title: AppLocaleKey.erpSectionJournalSettings.tr(),
                          expanded: _expanded.contains(_journalKey),
                          onToggle: () => _toggle(_journalKey),
                          child: _detailRows(_journalRows(data)),
                        ),
                        Gap(10.h),
                        ExpandableCard(
                          icon: Icons.location_on_rounded,
                          accent: AppColor.erpGreen(context),
                          title: AppLocaleKey.erpSectionNationalAddress.tr(),
                          expanded: _expanded.contains(_addressKey),
                          onToggle: () => _toggle(_addressKey),
                          child: _detailRows(_addressRows(data)),
                        ),
                        Gap(10.h),
                        ExpandableCard(
                          icon: Icons.receipt_long_rounded,
                          accent: AppColor.erpRed(context),
                          title: AppLocaleKey.erpSectionTaxCommercial.tr(),
                          expanded: _expanded.contains(_taxKey),
                          onToggle: () => _toggle(_taxKey),
                          child: _detailRows(_taxRows(data)),
                        ),
                        Gap(10.h),
                        ExpandableCard(
                          icon: Icons.settings_rounded,
                          accent: AppColor.erpPrimary(context),
                          title: context.locale.languageCode == 'ar'
                              ? 'الإعدادات'
                              : 'Settings',
                          expanded: _expanded.contains(_settingsKey),
                          onToggle: () => _toggle(_settingsKey),
                          child: _buildSettingsContent(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    final isAr = context.locale.languageCode == 'ar';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isAr ? 'تسجيل الخروج' : 'Logout'),
        content: Text(
          isAr
              ? 'هل أنت متأكد من رغبتك في تسجيل الخروج؟'
              : 'Are you sure you want to log out?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(isAr ? 'إلغاء' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              isAr ? 'خروج' : 'Logout',
              style: TextStyle(color: AppColor.erpRed(ctx)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await sl<AuthCubit>().logout();
    if (!mounted) return;
    NavigatorMethods.pushReplacementNamed(context, RoutesName.loginScreen);
  }

  Widget _buildSettingsContent(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    return BlocBuilder<AppThemeCubit, AppThemeState>(
      builder: (context, _) {
        final isDark = context.read<AppThemeCubit>().theme == ThemeEnum.dark;
        return Column(
          children: [
            // Theme toggle row
            InkWell(
              onTap: () => context.read<AppThemeCubit>().toggleTheme(),
              borderRadius: BorderRadius.circular(10.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Row(
                  children: [
                    Icon(
                      isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      size: 20.r,
                      color: AppColor.erpAmber(context),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAr ? 'المظهر' : 'Appearance',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColor.titleFormFiledColor(context),
                            ),
                          ),
                          Text(
                            isDark
                                ? (isAr ? 'الوضع الداكن' : 'Dark Mode')
                                : (isAr ? 'الوضع الفاتح' : 'Light Mode'),
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColor.darkTextColor(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isDark,
                      onChanged: (_) =>
                          context.read<AppThemeCubit>().toggleTheme(),
                      activeThumbColor: AppColor.erpPrimary(context),
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 16.h, color: AppColor.borderColor(context)),
            // Language toggle row
            InkWell(
              onTap: widget.onToggleLanguage,
              borderRadius: BorderRadius.circular(10.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: Row(
                  children: [
                    Icon(
                      Icons.language_rounded,
                      size: 20.r,
                      color: AppColor.erpPrimary(context),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAr ? 'اللغة' : 'Language',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColor.titleFormFiledColor(context),
                            ),
                          ),
                          Text(
                            isAr ? 'العربية' : 'English',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColor.darkTextColor(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      isAr ? 'EN' : 'AR',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColor.erpPrimary(context),
                      ),
                    ),
                    Gap(4.w),
                    Icon(
                      isAr
                          ? Icons.arrow_back_ios_new_rounded
                          : Icons.arrow_forward_ios_rounded,
                      size: 13.r,
                      color: AppColor.darkTextColor(context),
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 16.h, color: AppColor.borderColor(context)),
            // Logout row
            InkWell(
              onTap: _logout,
              borderRadius: BorderRadius.circular(10.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: Row(
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      size: 20.r,
                      color: AppColor.erpRed(context),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: Text(
                        isAr ? 'تسجيل الخروج' : 'Logout',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColor.erpRed(context),
                        ),
                      ),
                    ),
                    Icon(
                      isAr
                          ? Icons.arrow_back_ios_new_rounded
                          : Icons.arrow_forward_ios_rounded,
                      size: 13.r,
                      color: AppColor.erpRed(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRows(List<(String, String)> rows) {
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++)
          CompanyDetailRow(
            label: rows[i].$1,
            value: rows[i].$2,
            showDivider: i < rows.length - 1,
          ),
      ],
    );
  }

  List<(String, String)> _fiscalRows(CompanyProfileData data) {
    return [
      (AppLocaleKey.erpFiscalYearStart.tr(), data.fiscalYearStart),
      (AppLocaleKey.erpFiscalYearEnd.tr(), data.fiscalYearEnd),
      (
        AppLocaleKey.erpFiscalYearMonths.tr(),
        AppLocaleKey.erpValueMonths.tr(
          namedArgs: {'count': '${data.fiscalYearMonths}'},
        ),
      ),
    ];
  }

  List<(String, String)> _journalRows(CompanyProfileData data) {
    return [
      (AppLocaleKey.erpJournalCurrency.tr(), data.currencyKey.tr()),
      (AppLocaleKey.erpJournalFraction.tr(), data.currencyFractionKey.tr()),
      (
        AppLocaleKey.erpJournalAutoUpdate.tr(),
        data.journalAutoUpdate
            ? AppLocaleKey.erpEnabled.tr()
            : AppLocaleKey.erpDisabled.tr(),
      ),
      (AppLocaleKey.erpJournalCostCenters.tr(), data.costCentersKey.tr()),
      (AppLocaleKey.erpJournalConfigId.tr(), '#${data.configId}'),
    ];
  }

  List<(String, String)> _addressRows(CompanyProfileData data) {
    return [
      (AppLocaleKey.erpAddressCity.tr(), data.addressCityKey.tr()),
      (AppLocaleKey.erpAddressCountry.tr(), data.addressCountryKey.tr()),
      (AppLocaleKey.erpAddressDistrict.tr(), data.addressDistrictKey.tr()),
      (AppLocaleKey.erpAddressStreet.tr(), data.addressStreetKey.tr()),
      (AppLocaleKey.erpAddressBuilding.tr(), data.buildingNo),
      (AppLocaleKey.erpAddressPostal.tr(), data.postalCode),
      (AppLocaleKey.erpAddressExtra.tr(), data.additionalNo),
      (AppLocaleKey.erpContactPhone.tr(), data.phone),
      (AppLocaleKey.erpContactEmail.tr(), data.email),
    ];
  }

  List<(String, String)> _taxRows(CompanyProfileData data) {
    return [
      (AppLocaleKey.erpTaxNumber.tr(), data.taxNumber),
      (
        AppLocaleKey.erpCommercialRegistration.tr(),
        data.commercialRegistration,
      ),
      (AppLocaleKey.erpTaxRateLabel.tr(), data.taxRate),
      (AppLocaleKey.erpPreviousTaxRate.tr(), data.previousTaxRate),
      (AppLocaleKey.erpTaxPeriod.tr(), data.taxPeriodKey.tr()),
    ];
  }
}
