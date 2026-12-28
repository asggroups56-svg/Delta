import 'package:my_template/core/utils/app_locale_key.dart';

/// Mock profile data for the dark Company Profile screen.
///
/// Only labels live in localization; these values mirror the company record
/// (CR, VAT, config, fiscal year, address and contact data) until the real
/// Company endpoint is wired to this screen.
class CompanyProfileData {
  final String nameKey;
  final String nameEnKey;
  final String locationKey;
  final String commercialRegistration;
  final String taxNumber;
  final String configId;
  final String fiscalYear;
  final String fiscalYearStart;
  final String fiscalYearEnd;
  final int fiscalYearMonths;
  final String taxRate;
  final String previousTaxRate;
  final String currencyKey;
  final String currencyFractionKey;
  final bool journalAutoUpdate;
  final String costCentersKey;
  final String addressCityKey;
  final String addressCountryKey;
  final String addressDistrictKey;
  final String addressStreetKey;
  final String buildingNo;
  final String postalCode;
  final String additionalNo;
  final String phone;
  final String email;
  final String taxPeriodKey;

  const CompanyProfileData({
    required this.nameKey,
    required this.nameEnKey,
    required this.locationKey,
    required this.commercialRegistration,
    required this.taxNumber,
    required this.configId,
    required this.fiscalYear,
    required this.fiscalYearStart,
    required this.fiscalYearEnd,
    required this.fiscalYearMonths,
    required this.taxRate,
    required this.previousTaxRate,
    required this.currencyKey,
    required this.currencyFractionKey,
    required this.journalAutoUpdate,
    required this.costCentersKey,
    required this.addressCityKey,
    required this.addressCountryKey,
    required this.addressDistrictKey,
    required this.addressStreetKey,
    required this.buildingNo,
    required this.postalCode,
    required this.additionalNo,
    required this.phone,
    required this.email,
    required this.taxPeriodKey,
  });

  static const CompanyProfileData mock = CompanyProfileData(
    nameKey: AppLocaleKey.erpCompanyName,
    nameEnKey: AppLocaleKey.erpCompanyNameEn,
    locationKey: AppLocaleKey.erpCompanyLocation,
    commercialRegistration: '1010473758',
    taxNumber: '310501521600003',
    configId: '1',
    fiscalYear: '2026',
    fiscalYearStart: '01/01/2026',
    fiscalYearEnd: '31/12/2026',
    fiscalYearMonths: 12,
    taxRate: '15%',
    previousTaxRate: '5%',
    currencyKey: AppLocaleKey.erpCurrencySar,
    currencyFractionKey: AppLocaleKey.erpCurrencyFraction,
    journalAutoUpdate: true,
    costCentersKey: AppLocaleKey.erpJournalCostCentersValue,
    addressCityKey: AppLocaleKey.erpCityRiyadh,
    addressCountryKey: AppLocaleKey.erpCountrySaudi,
    addressDistrictKey: AppLocaleKey.erpDistrictAlOlaya,
    addressStreetKey: AppLocaleKey.erpStreetKingFahd,
    buildingNo: '7456',
    postalCode: '12214',
    additionalNo: '2345',
    phone: '+966112345678',
    email: 'info@asg-delta.com',
    taxPeriodKey: AppLocaleKey.erpTaxPeriodQuarterly,
  );
}
