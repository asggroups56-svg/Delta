import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/custom_form_field/custom_form_field.dart';
import 'package:my_template/core/error/failures.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/lookup/data/models/chart_of_account_light_model.dart';
import 'package:my_template/features/lookup/data/models/currency_data_light_model.dart';
import 'package:my_template/features/lookup/data/repository/lookup_repo.dart';
import 'package:my_template/features/lookup/presentation/widgets/chart_of_account_dropdown.dart';

class ChartOfAccountReportFilterSelection {
  final num? fromAccountNo;
  final num? toAccountNo;
  final String? fromCurrencyCode;
  final String? toCurrencyCode;
  final int? fromAccountLevel;
  final int? toAccountLevel;
  final int accountType;
  final int finalAccount;
  final String reportName;
  final String exportType;

  const ChartOfAccountReportFilterSelection({
    this.fromAccountNo,
    this.toAccountNo,
    this.fromCurrencyCode,
    this.toCurrencyCode,
    this.fromAccountLevel,
    this.toAccountLevel,
    required this.accountType,
    required this.finalAccount,
    required this.reportName,
    required this.exportType,
  });
}

class ChartOfAccountReportFilterBottomSheetWidget extends StatefulWidget {
  final String title;
  final String initialExportType;

  const ChartOfAccountReportFilterBottomSheetWidget({
    super.key,
    required this.title,
    required this.initialExportType,
  });

  static Future<ChartOfAccountReportFilterSelection?> show(
    BuildContext context, {
    required String title,
    String initialExportType = 'pdf',
  }) {
    return showModalBottomSheet<ChartOfAccountReportFilterSelection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChartOfAccountReportFilterBottomSheetWidget(
        title: title,
        initialExportType: initialExportType,
      ),
    );
  }

  @override
  State<ChartOfAccountReportFilterBottomSheetWidget> createState() =>
      _ChartOfAccountReportFilterBottomSheetWidgetState();
}

class _ChartOfAccountReportFilterBottomSheetWidgetState
    extends State<ChartOfAccountReportFilterBottomSheetWidget> {
  ChartOfAccountLightModel? _fromAccount;
  ChartOfAccountLightModel? _toAccount;
  final _fromLevelController = TextEditingController();
  final _toLevelController = TextEditingController();

  int _accountType = 2;
  int _finalAccount = 4;
  String _reportName = 'AGL004';
  late String _exportType;
  Future<Either<Failure, CurrencyDataLightResponse>>? _currencyDataFuture;
  String? _fromCurrencyCode;
  String? _toCurrencyCode;
  String? _validationMessage;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _exportType = widget.initialExportType;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _currencyDataFuture ??= sl<LookupRepo>().getCurrencyDataLight(
      languageCode: Localizations.localeOf(context).languageCode,
    );
  }

  @override
  void dispose() {
    _fromLevelController.dispose();
    _toLevelController.dispose();
    super.dispose();
  }

  void _submit() {
    final fromAccountNo = _fromAccount?.accountNo;
    final toAccountNo = _toAccount?.accountNo;
    final fromAccountLevel = _parseLevel(_fromLevelController);
    final toAccountLevel = _parseLevel(_toLevelController);

    if ((_fromLevelController.text.trim().isNotEmpty &&
            fromAccountLevel == null) ||
        (_toLevelController.text.trim().isNotEmpty && toAccountLevel == null)) {
      setState(() {
        _validationMessage = _isArabic
            ? 'أدخل مستوى حساب صحيحاً'
            : 'Enter a valid account level';
      });
      return;
    }

    if (fromAccountNo != null &&
        toAccountNo != null &&
        fromAccountNo > toAccountNo) {
      setState(() {
        _validationMessage = _isArabic
            ? 'رقم الحساب من يجب أن يكون أقل من أو يساوي رقم الحساب إلى'
            : 'From account must be less than or equal to To account';
      });
      return;
    }
    if (fromAccountLevel != null &&
        toAccountLevel != null &&
        fromAccountLevel > toAccountLevel) {
      setState(() {
        _validationMessage = _isArabic
            ? 'مستوى البداية يجب أن يكون أقل من أو يساوي مستوى النهاية'
            : 'From level must be less than or equal to To level';
      });
      return;
    }

    Navigator.pop(
      context,
      ChartOfAccountReportFilterSelection(
        fromAccountNo: fromAccountNo,
        toAccountNo: toAccountNo,
        fromCurrencyCode: _fromCurrencyCode,
        toCurrencyCode: _toCurrencyCode,
        fromAccountLevel: fromAccountLevel,
        toAccountLevel: toAccountLevel,
        accountType: _accountType,
        finalAccount: _finalAccount,
        reportName: _reportName,
        exportType: _exportType,
      ),
    );
  }

  int? _parseLevel(TextEditingController controller) =>
      int.tryParse(controller.text.trim());

  void _reset() {
    setState(() {
      _fromAccount = null;
      _toAccount = null;
      _fromCurrencyCode = null;
      _toCurrencyCode = null;
      _fromLevelController.clear();
      _toLevelController.clear();
      _accountType = 2;
      _finalAccount = 4;
      _reportName = 'AGL004';
      _exportType = widget.initialExportType;
      _validationMessage = null;
    });
  }

  String get _exportLabel {
    switch (_exportType) {
      case 'excel':
        return 'Excel';
      case 'excelformatted':
        return 'Excel PRO';
      case 'word':
        return 'Word';
      default:
        return 'PDF';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColor.darkBackground : AppColor.scaffoldColor(context);
    final cardBg = isDark ? AppColor.darkSurface : AppColor.cardColor(context);
    final fieldBg = isDark ? AppColor.darkSurfaceVariant : const Color(0xFFF8FAFC);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final muted = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);
    final primary = isDark ? AppColor.darkPrimary : AppColor.primaryColor(context);
    final green = isDark ? AppColor.darkSuccess : const Color(0xFF059669);
    final purple = isDark ? AppColor.darkPurple : const Color(0xFF7C3AED);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border(top: BorderSide(color: border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Drag Handle ───────────────────────────────────────────
              Gap(10.h),
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: muted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              Gap(12.h),

              // ── Header ────────────────────────────────────────────────
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Container(
                      width: 42.r,
                      height: 42.r,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColor.darkPrimaryContainer.withValues(alpha: 0.45)
                            : primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Icon(
                        Icons.account_tree_rounded,
                        color: primary,
                        size: 20.r,
                      ),
                    ),
                    Gap(11.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Gap(2.h),
                          Text(
                            'Chart of Accounts • $_reportName',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: muted,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Gap(8.w),
                    _headerIconButton(
                      icon: Icons.refresh_rounded,
                      tooltip: _isArabic ? 'إعادة ضبط' : 'Reset',
                      bg: cardBg,
                      border: border,
                      color: titleColor,
                      onTap: _reset,
                    ),
                    Gap(8.w),
                    _headerIconButton(
                      icon: Icons.close_rounded,
                      tooltip: _isArabic ? 'إغلاق' : 'Close',
                      bg: cardBg,
                      border: border,
                      color: titleColor,
                      onTap: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Gap(14.h),

              // ── Scrollable Cards ──────────────────────────────────────
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Card 1: Account Range
                      _sectionCard(
                        cardBg: cardBg,
                        border: border,
                        accent: primary,
                        title: _isArabic ? 'نطاق الحسابات' : 'Account range',
                        titleColor: titleColor,
                        badgeText: _isArabic
                            ? 'الشجرة المحاسبية'
                            : 'Accounts Tree',
                        children: [
                          ChartOfAccountDropdown(
                            title: _isArabic ? 'من حساب' : 'From account',
                            hintText: _isArabic
                                ? 'كل الحسابات'
                                : 'All accounts',
                            accountType: null,
                            includeAccountRangeFields: false,
                            includeAccountsHasCostCenters: false,
                            initialValue: _fromAccount,
                            onSelected: (account) {
                              setState(() {
                                _fromAccount = account;
                                _fromCurrencyCode =
                                    account?.currencyCode?.toString();
                                _fromLevelController.text =
                                    account?.accountLevel.toString() ?? '';
                                _validationMessage = null;
                              });
                            },
                          ),
                          Gap(12.h),
                          ChartOfAccountDropdown(
                            title: _isArabic ? 'إلى حساب' : 'To account',
                            hintText: _isArabic
                                ? 'كل الحسابات'
                                : 'All accounts',
                            accountType: null,
                            includeAccountRangeFields: false,
                            includeAccountsHasCostCenters: false,
                            initialValue: _toAccount,
                            onSelected: (account) {
                              setState(() {
                                _toAccount = account;
                                _toCurrencyCode =
                                    account?.currencyCode?.toString();
                                _toLevelController.text =
                                    account?.accountLevel.toString() ?? '';
                                _validationMessage = null;
                              });
                            },
                          ),
                        ],
                      ),
                      Gap(12.h),

                      // Card 2: Currencies & Levels
                      _sectionCard(
                        cardBg: cardBg,
                        border: border,
                        accent: green,
                        title: _isArabic
                            ? 'العملات والمستويات'
                            : 'Currencies & levels',
                        titleColor: titleColor,
                        children: [
                          _buildCurrencyFields(
                            fieldBg: fieldBg,
                            border: border,
                            titleColor: titleColor,
                            muted: muted,
                          ),
                          Gap(12.h),
                          Row(
                            children: [
                              Expanded(
                                child: _levelField(
                                  controller: _fromLevelController,
                                  label: _isArabic ? 'من مستوى' : 'From level',
                                  fieldBg: fieldBg,
                                  border: border,
                                  titleColor: titleColor,
                                  muted: muted,
                                ),
                              ),
                              Gap(10.w),
                              Expanded(
                                child: _levelField(
                                  controller: _toLevelController,
                                  label: _isArabic ? 'إلى مستوى' : 'To level',
                                  fieldBg: fieldBg,
                                  border: border,
                                  titleColor: titleColor,
                                  muted: muted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Gap(12.h),

                      // Card 3: Report & Export Options
                      _sectionCard(
                        cardBg: cardBg,
                        border: border,
                        accent: purple,
                        title: _isArabic
                            ? 'خيارات التقرير والتصدير'
                            : 'Report & export options',
                        titleColor: titleColor,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _dropdown<int>(
                                  label: _isArabic
                                      ? 'نوع الحساب'
                                      : 'Account type',
                                  value: _accountType,
                                  fieldBg: fieldBg,
                                  border: border,
                                  titleColor: titleColor,
                                  muted: muted,
                                  options: [
                                    (0, _isArabic ? 'رئيسي' : 'Main'),
                                    (1, _isArabic ? 'فرعي' : 'Sub'),
                                    (2, _isArabic ? 'الجميع' : 'All'),
                                  ],
                                  onChanged: (value) =>
                                      setState(() => _accountType = value),
                                ),
                              ),
                              Gap(10.w),
                              Expanded(
                                child: _dropdown<int>(
                                  label: _isArabic
                                      ? 'القوائم النهائية'
                                      : 'Final account',
                                  value: _finalAccount,
                                  fieldBg: fieldBg,
                                  border: border,
                                  titleColor: titleColor,
                                  muted: muted,
                                  options: [
                                    (0, _isArabic ? 'بدون' : 'None'),
                                    (
                                      1,
                                      _isArabic
                                          ? 'متاجرة وتشغيل'
                                          : 'Trading & operating',
                                    ),
                                    (
                                      2,
                                      _isArabic
                                          ? 'الأرباح والخسائر'
                                          : 'Profit & loss',
                                    ),
                                    (
                                      3,
                                      _isArabic ? 'الميزانية' : 'Balance sheet',
                                    ),
                                    (4, _isArabic ? 'الجميع' : 'All'),
                                  ],
                                  onChanged: (value) =>
                                      setState(() => _finalAccount = value),
                                ),
                              ),
                            ],
                          ),
                          Gap(12.h),
                          _dropdown<String>(
                            label: _isArabic ? 'شكل التقرير' : 'Report format',
                            value: _reportName,
                            fieldBg: fieldBg,
                            border: border,
                            titleColor: titleColor,
                            muted: muted,
                            options: [
                              (
                                'AGL001',
                                _isArabic
                                    ? 'بدون أرصدة (AGL001)'
                                    : 'Without balances (AGL001)',
                              ),
                              (
                                'AGL002',
                                _isArabic
                                    ? 'بالأرصدة (AGL002)'
                                    : 'With balances (AGL002)',
                              ),
                              (
                                'AGL002a',
                                _isArabic
                                    ? 'بالملاحظات (AGL002a)'
                                    : 'With notes (AGL002a)',
                              ),
                              (
                                'AGL001A',
                                _isArabic ? 'شجري (AGL001A)' : 'Tree (AGL001A)',
                              ),
                              (
                                'AGL004',
                                _isArabic
                                    ? 'بالعملات (AGL004)'
                                    : 'By currency (AGL004)',
                              ),
                            ],
                            onChanged: (value) =>
                                setState(() => _reportName = value),
                          ),
                          Gap(12.h),
                          Text(
                            _isArabic ? 'صيغة التصدير' : 'Export format',
                            style: TextStyle(
                              color: muted,
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Gap(8.h),
                          _buildExportSelector(
                            primary: primary,
                            fieldBg: fieldBg,
                            border: border,
                            titleColor: titleColor,
                            muted: muted,
                            isDark: isDark,
                          ),
                        ],
                      ),

                      if (_validationMessage != null) ...[
                        Gap(12.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            _validationMessage!,
                            style: TextStyle(
                              color: Colors.red.shade400,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // ── Sticky Footer Actions ─────────────────────────────────
              Container(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 14.h),
                decoration: BoxDecoration(
                  color: sheetBg,
                  border: Border(top: BorderSide(color: border, width: 1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 48.h,
                        child: ElevatedButton.icon(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: isDark
                                ? AppColor.darkBackground
                                : Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13.r),
                            ),
                          ),
                          icon: Icon(
                            switch (_exportType) {
                              'excel' => Icons.table_chart_rounded,
                              'excelformatted' => Icons.grid_on_rounded,
                              'word' => Icons.description_rounded,
                              _ => Icons.picture_as_pdf_rounded,
                            },
                            size: 19.r,
                          ),
                          label: Text(
                            _isArabic
                                ? 'عرض التقرير ($_exportLabel)'
                                : 'View Report ($_exportLabel)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: SizedBox(
                        height: 48.h,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: cardBg,
                            foregroundColor: titleColor,
                            side: BorderSide(color: border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13.r),
                            ),
                          ),
                          child: Text(
                            _isArabic ? 'إلغاء' : 'Cancel',
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required String tooltip,
    required Color bg,
    required Color border,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11.r),
        child: Container(
          width: 38.r,
          height: 38.r,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(11.r),
            border: Border.all(color: border),
          ),
          child: Icon(icon, size: 19.r, color: color),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required Color cardBg,
    required Color border,
    required Color accent,
    required String title,
    required Color titleColor,
    String? badgeText,
    required List<Widget> children,
  }) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 3.5.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              Gap(8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (badgeText != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: accent.withValues(alpha: 0.28)),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: accent,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          Gap(12.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildExportSelector({
    required Color primary,
    required Color fieldBg,
    required Color border,
    required Color titleColor,
    required Color muted,
    required bool isDark,
  }) {
    final formats = <(String, String, IconData)>[
      ('pdf', 'PDF', Icons.picture_as_pdf_rounded),
      ('excel', 'Excel', Icons.table_chart_outlined),
      ('excelformatted', 'Excel+', Icons.grid_on_rounded),
      ('word', 'Word', Icons.description_outlined),
    ];

    return Row(
      children: [
        for (var i = 0; i < formats.length; i++) ...[
          if (i > 0) Gap(7.w),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _exportType = formats[i].$1),
              borderRadius: BorderRadius.circular(10.r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 4.w),
                decoration: BoxDecoration(
                  color: _exportType == formats[i].$1
                      ? (isDark
                            ? AppColor.darkPrimaryContainer.withValues(
                                alpha: 0.45,
                              )
                            : primary.withValues(alpha: 0.1))
                      : fieldBg,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: _exportType == formats[i].$1 ? primary : border,
                    width: _exportType == formats[i].$1 ? 1.2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      formats[i].$3,
                      size: 14.r,
                      color: _exportType == formats[i].$1 ? primary : muted,
                    ),
                    Gap(4.w),
                    Flexible(
                      child: Text(
                        formats[i].$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: _exportType == formats[i].$1
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: _exportType == formats[i].$1
                              ? primary
                              : titleColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCurrencyFields({
    required Color fieldBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    return FutureBuilder<Either<Failure, CurrencyDataLightResponse>>(
      future: _currencyDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final result = snapshot.data;
        if (result == null) {
          return Text(
            _isArabic ? 'تعذر تحميل العملات' : 'Unable to load currency data',
            style: TextStyle(color: Colors.red.shade400, fontSize: 12.sp),
          );
        }
        return result.fold(
          (failure) => Text(
            failure.errMessage,
            style: TextStyle(color: Colors.red.shade400, fontSize: 12.sp),
          ),
          (response) {
            final currencies = response.currencies;
            if (currencies.isEmpty) {
              return Text(
                _isArabic ? 'لا توجد عملات' : 'No currencies available',
                style: TextStyle(color: Colors.red.shade400, fontSize: 12.sp),
              );
            }
            final currencyCodes = currencies
                .map((currency) => currency.currencyCode)
                .toSet();
            final fromCode = currencyCodes.contains(_fromCurrencyCode)
                ? _fromCurrencyCode
                : null;
            final toCode = currencyCodes.contains(_toCurrencyCode)
                ? _toCurrencyCode
                : null;
            return Row(
              children: [
                Expanded(
                  child: _labeledDropdown<String?>(
                    label: _isArabic ? 'من عملة' : 'From currency',
                    value: fromCode,
                    hint: _isArabic ? 'كل العملات' : 'All currencies',
                    fieldBg: fieldBg,
                    border: border,
                    titleColor: titleColor,
                    muted: muted,
                    items: currencies
                        .map(
                          (currency) => DropdownMenuItem<String?>(
                            value: currency.currencyCode,
                            child: Text(
                              '${currency.currencyName} (${currency.currencyCode})',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: titleColor,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _fromCurrencyCode = value),
                  ),
                ),
                Gap(10.w),
                Expanded(
                  child: _labeledDropdown<String?>(
                    label: _isArabic ? 'إلى عملة' : 'To currency',
                    value: toCode,
                    hint: _isArabic ? 'كل العملات' : 'All currencies',
                    fieldBg: fieldBg,
                    border: border,
                    titleColor: titleColor,
                    muted: muted,
                    items: currencies
                        .map(
                          (currency) => DropdownMenuItem<String?>(
                            value: currency.currencyCode,
                            child: Text(
                              '${currency.currencyName} (${currency.currencyCode})',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: titleColor,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _toCurrencyCode = value),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _levelField({
    required TextEditingController controller,
    required String label,
    required Color fieldBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: muted,
            fontSize: 11.5.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        Gap(6.h),
        CustomFormField(
          width: double.infinity,
          radius: 11.r,
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
      ],
    );
  }

  Widget _labeledDropdown<T>({
    required String label,
    required T value,
    String? hint,
    required Color fieldBg,
    required Color border,
    required Color titleColor,
    required Color muted,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: muted,
            fontSize: 11.5.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        Gap(6.h),
        DropdownButtonFormField<T>(
          key: ValueKey('$label-$value'),
          initialValue: value,
          isExpanded: true,
          dropdownColor: fieldBg,
          style: TextStyle(
            color: titleColor,
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w600,
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: muted,
            size: 18.r,
          ),
          hint: hint == null
              ? null
              : Text(
                  hint,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: muted, fontSize: 12.sp),
                ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: fieldBg,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 11.w,
              vertical: 11.h,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11.r),
              borderSide: BorderSide(color: border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11.r),
              borderSide: BorderSide(
                color: AppColor.primaryColor(context),
                width: 1.2,
              ),
            ),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required Color fieldBg,
    required Color border,
    required Color titleColor,
    required Color muted,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) {
    return _labeledDropdown<T>(
      label: label,
      value: value,
      fieldBg: fieldBg,
      border: border,
      titleColor: titleColor,
      muted: muted,
      items: [
        for (final (optionValue, optionLabel) in options)
          DropdownMenuItem<T>(
            value: optionValue,
            child: Text(
              optionLabel,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: titleColor,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
      onChanged: (nextValue) {
        if (nextValue != null) onChanged(nextValue);
      },
    );
  }
}
