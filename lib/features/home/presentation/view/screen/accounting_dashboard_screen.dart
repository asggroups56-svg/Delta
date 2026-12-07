import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/in_app_web_links.dart';
import 'package:my_template/core/utils/navigator_methods.dart';
import 'package:my_template/features/auth/presentation/view/cubit/auth_cubit.dart';
import 'package:my_template/features/home/presentation/view/widget/accounting_ui.dart';
import 'package:my_template/features/home/presentation/view/widget/ai_fab_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/bank_card_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/cash_card_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/dashboard_top_header_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/general_journal_card_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/in_app_page_card_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/new_entry_bottom_sheet_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/purchases_card_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/sales_card_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/side_drawer_accounting_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/tax_returns_card_widget.dart';
import 'package:my_template/features/lookup/presentation/widgets/accounts_tree_section.dart';
import 'package:my_template/features/lookup/presentation/widgets/assistant_codes_tree_section.dart';
import 'package:my_template/features/lookup/presentation/widgets/cost_centers_tree_section.dart';
import 'package:my_template/features/reports/data/repository/reports_repo.dart';
import 'package:my_template/features/reports/presentation/view/screen/cash_voucher_webview_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/general_journal_webview_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/in_app_web_page_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/tax_invoice_webview_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/vat_returns_screen.dart';

class AccountingDashboardScreen extends StatefulWidget {
  final bool embeddedInShell;
  final VoidCallback? onToggleLanguage;
  final int initialView;
  final double initialScrollOffset;

  const AccountingDashboardScreen({
    super.key,
    this.embeddedInShell = false,
    this.onToggleLanguage,
    this.initialView = 0,
    this.initialScrollOffset = 0,
  });

  @override
  State<AccountingDashboardScreen> createState() =>
      _AccountingDashboardScreenState();
}

class _AccountingDashboardScreenState extends State<AccountingDashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<AccountsTreeSectionState> _accountsTreeKey =
      GlobalKey<AccountsTreeSectionState>();
  final GlobalKey<AssistantCodesTreeSectionState> _assistantTreeKey =
      GlobalKey<AssistantCodesTreeSectionState>();
  final GlobalKey<CostCentersTreeSectionState> _costCentersTreeKey =
      GlobalKey<CostCentersTreeSectionState>();

  late final ScrollController _scrollController;
  late int _currentView;
  int _dashboardFilter = 0;
  bool _accountsOpen = false;
  bool _assistantOpen = false;
  bool _costCentersOpen = false;

  bool get _anyTreeOpen => _accountsOpen || _assistantOpen || _costCentersOpen;

  @override
  void initState() {
    super.initState();
    _currentView = widget.initialView;
    _scrollController = ScrollController(
      initialScrollOffset: widget.initialScrollOffset,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleAllTrees() {
    final nextOpen = !_anyTreeOpen;
    _accountsTreeKey.currentState?.setSectionOpen(nextOpen);
    _assistantTreeKey.currentState?.setSectionOpen(nextOpen);
    _costCentersTreeKey.currentState?.setSectionOpen(nextOpen);
    setState(() {
      _accountsOpen = nextOpen;
      _assistantOpen = nextOpen;
      _costCentersOpen = nextOpen;
    });
  }

  bool get _isAr => context.locale.languageCode == 'ar';
  String _t(String ar, String en) => _isAr ? ar : en;

  Future<void> _toggleLanguage() async {
    if (widget.onToggleLanguage != null) {
      widget.onToggleLanguage!();
      return;
    }
    if (context.locale.languageCode == 'ar') {
      await context.setLocale(const Locale('en'));
    } else {
      await context.setLocale(const Locale('ar'));
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _logout() async {
    await sl<AuthCubit>().logout();
    if (!mounted) return;
    NavigatorMethods.pushReplacementNamed(context, RoutesName.loginScreen);
  }

  void _openTaxInvoice() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const TaxInvoiceWebViewScreen()),
    );
  }

  void _openGeneralJournal() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const GeneralJournalWebViewScreen(),
      ),
    );
  }

  void _openCashVoucher(int voucherType) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CashVoucherWebViewScreen(voucherType: voucherType),
      ),
    );
  }

  void _openWebPage(Uri uri, String title) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => InAppWebPageScreen(uri: uri, title: title),
      ),
    );
  }

  void _openVatReturns() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => VatReturnsScreen(reportsRepo: sl<ReportsRepo>()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColor.scaffoldColor(context),
      drawer: widget.embeddedInShell
          ? null
          : SideDrawerAccountingWidget(onTap: _logout, openAiChatTap: () {}),
      floatingActionButton: widget.embeddedInShell ? null : const AiFabWidget(),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DashboardTopHeaderWidget(
                title: AppLocaleKey.moduleAccounting.tr(),
                subtitle: _t('المركز المالي', 'Finance Hub'),
                onToggleLanguage: _toggleLanguage,
                onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              Gap(12.h),
              _buildViewSwitcher(context),
              Gap(14.h),
              if (_currentView == 0)
                _buildTreesTab(context)
              else
                _buildDashboardTab(context),
              Gap(widget.embeddedInShell ? 110.h : 80.h),
            ],
          ),
        ),
      ),
    );
  }

  // ── Segmented Workspace Switcher ────────────────────────────────────────────

  Widget _buildViewSwitcher(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        padding: EdgeInsets.all(4.r),
        decoration: BoxDecoration(
          color: AppColor.cardColor(context),
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(
            color: AppColor.borderColor(
              context,
            ).withValues(alpha: isDark ? 0.75 : 0.9),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF0F172A,
              ).withValues(alpha: isDark ? 0.22 : 0.045),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _switcherTab(
                context,
                index: 0,
                icon: Icons.account_tree_rounded,
                label: _t('شجرة الحسابات', 'Chart of Accounts'),
              ),
            ),
            Gap(6.w),
            Expanded(
              child: _switcherTab(
                context,
                index: 1,
                icon: Icons.dashboard_customize_rounded,
                label: _t('لوحة المؤشرات', 'Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switcherTab(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _currentView == index;
    final primary = AppColor.primaryColor(context);

    return GestureDetector(
      onTap: () {
        if (_currentView != index) {
          setState(() => _currentView = index);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF1E40AF), Color(0xFF2563EB)],
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                )
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(11.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16.r,
              color: isSelected
                  ? Colors.white
                  : AppColor.darkTextColor(context),
            ),
            Gap(7.w),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? Colors.white
                      : AppColor.titleFormFiledColor(context),
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tab 0: Clean Accounting Trees Stack ─────────────────────────────────────

  Widget _buildTreesTab(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTreesHero(context),
          Gap(14.h),
          AccountsTreeSection(
            key: _accountsTreeKey,
            autoLoad: false,
            initiallyOpen: false,
            onSectionOpenChanged: (open) {
              if (_accountsOpen != open) {
                setState(() => _accountsOpen = open);
              }
            },
          ),
          Gap(12.h),
          AssistantCodesTreeSection(
            key: _assistantTreeKey,
            autoLoad: false,
            initiallyOpen: false,
            onSectionOpenChanged: (open) {
              if (_assistantOpen != open) {
                setState(() => _assistantOpen = open);
              }
            },
          ),
          Gap(12.h),
          CostCentersTreeSection(
            key: _costCentersTreeKey,
            autoLoad: false,
            initiallyOpen: false,
            onSectionOpenChanged: (open) {
              if (_costCentersOpen != open) {
                setState(() => _costCentersOpen = open);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTreesHero(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF122B63), Color(0xFF1E40AF), Color(0xFF2563EB)],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF1E40AF,
            ).withValues(alpha: isDark ? 0.35 : 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -26.r,
            right: -18.w,
            child: Container(
              width: 92.r,
              height: 92.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -34.r,
            right: 46.w,
            child: Container(
              width: 76.r,
              height: 76.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(14.w, 14.h, 12.w, 14.h),
            child: Row(
              children: [
                Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.20),
                    ),
                  ),
                  child: Icon(
                    Icons.account_tree_rounded,
                    size: 21.r,
                    color: Colors.white,
                  ),
                ),
                Gap(11.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              _t('الشجرات المحاسبية', 'Accounting Trees'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                fontFamily: 'Tajawal',
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          Gap(7.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Text(
                              '3',
                              style: TextStyle(
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ),
                        ],
                      ),
                      Gap(3.h),
                      Text(
                        _t(
                          'الحسابات · الأكواد المساعدة · مراكز التكلفة',
                          'Accounts · assistant codes · cost centers',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.72),
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ],
                  ),
                ),
                Gap(8.w),
                _buildTreesToggleButton(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTreesToggleButton(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _toggleAllTrees,
        borderRadius: BorderRadius.circular(12.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: _anyTreeOpen ? 0.24 : 0.16),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _anyTreeOpen
                    ? Icons.unfold_less_rounded
                    : Icons.unfold_more_rounded,
                size: 15.r,
                color: Colors.white,
              ),
              Gap(5.w),
              Text(
                _anyTreeOpen
                    ? _t('لم الكل', 'Collapse all')
                    : _t('فتح الكل', 'Expand all'),
                style: TextStyle(
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: 'Tajawal',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tab 1: Unified ERP Dashboard (uses accounting_ui.dart) ──────────────────

  Widget _buildDashboardTab(BuildContext context) {
    final showAll = _dashboardFilter == 0;
    final showSales = showAll || _dashboardFilter == 1;
    final showBanking = showAll || _dashboardFilter == 2;
    final showVouchers = showAll || _dashboardFilter == 3;
    final showTax = showAll || _dashboardFilter == 4;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildDashboardFilterBar(context),
          Gap(16.h),

          if (showSales) ...[
            AccountingSectionHeader(
              accent: const Color(0xFF0284C7),
              title: _t('المبيعات والمشتريات', 'Sales & Purchases'),
              subtitle: _t(
                'متابعة الفواتير وتحليل الإيرادات والمصروفات',
                'Track invoices, revenue & vendor bills',
              ),
              badge: _t('4 وحدات', '4 Modules'),
            ),
            Gap(12.h),
            const SalesCardWidget(),
            Gap(14.h),
            const PurchasesCardWidget(),
            Gap(12.h),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildComplianceCard(
                      context,
                      accent: const Color(0xFFDC2626),
                      icon: Icons.request_quote_rounded,
                      title: _t('المشتريات الضريبية', 'Tax Purchases'),
                      subtitle: _t(
                        'فواتير المشتريات الخاضعة للضريبة',
                        'VAT purchase invoices',
                      ),
                      actionLabel: _t('فتح', 'Open'),
                      onTap: () => _openWebPage(
                        InAppWebLinks.taxPurchases,
                        _t('المشتريات الضريبية', 'Tax Purchases'),
                      ),
                    ),
                  ),
                  Gap(12.w),
                  Expanded(
                    child: _buildComplianceCard(
                      context,
                      accent: const Color(0xFF0891B2),
                      icon: Icons.pending_actions_rounded,
                      title: _t('الفواتير المبدئية', 'Preliminary Invoices'),
                      subtitle: _t(
                        'الفواتير المبدئية قبل الاعتماد',
                        'Draft invoices before approval',
                      ),
                      actionLabel: _t('فتح', 'Open'),
                      onTap: () => _openWebPage(
                        InAppWebLinks.preliminaryInvoices,
                        _t('الفواتير المبدئية', 'Preliminary Invoices'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (showBanking || showVouchers || showTax) Gap(24.h),
          ],

          if (showBanking) ...[
            AccountingSectionHeader(
              accent: const Color(0xFF0D9488),
              title: _t('البنوك والخزينة', 'Banking & Treasury'),
              subtitle: _t(
                'الحسابات البنكية وكشوف الحساب وأرصدة النقدية',
                'Bank accounts, statements & cash on hand',
              ),
              badge: _t('2 وحدة', '2 Modules'),
            ),
            Gap(12.h),
            const BankCardWidget(),
            Gap(14.h),
            const CashCardWidget(),
            if (showVouchers || showTax) Gap(24.h),
          ],

          if (showVouchers) ...[
            AccountingSectionHeader(
              accent: const Color(0xFF0D9488),
              title: _t('سندات القبض والصرف', 'Cash Vouchers'),
              subtitle: _t(
                'إدخال سندات القبض والصرف والمصروفات الخاضعة للضريبة',
                'Receipt, payment & taxable-expense vouchers',
              ),
              badge: _t('3 خدمات', '3 Services'),
            ),
            Gap(12.h),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildComplianceCard(
                      context,
                      accent: const Color(0xFF059669),
                      icon: Icons.receipt_long_rounded,
                      title: _t('سندات القبض', 'Receipt Vouchers'),
                      subtitle: _t(
                        'إصدار سندات القبض',
                        'Issue receipt vouchers',
                      ),
                      actionLabel: _t('فتح', 'Open'),
                      onTap: () => _openCashVoucher(1),
                    ),
                  ),
                  Gap(12.w),
                  Expanded(
                    child: _buildComplianceCard(
                      context,
                      accent: const Color(0xFFD97706),
                      icon: Icons.payments_rounded,
                      title: _t('سندات الصرف', 'Payment Vouchers'),
                      subtitle: _t(
                        'إصدار سندات الصرف',
                        'Issue payment vouchers',
                      ),
                      actionLabel: _t('فتح', 'Open'),
                      onTap: () => _openCashVoucher(2),
                    ),
                  ),
                ],
              ),
            ),
            Gap(12.h),
            InAppPageCardWidget(
              accent: const Color(0xFF7C3AED),
              icon: Icons.request_quote_rounded,
              title: _t('مصروفات خاضعة للضريبة', 'Taxable Expenses'),
              subtitle: _t(
                'تسجيل المصروفات الخاضعة لضريبة القيمة المضافة',
                'Record expenses that carry VAT',
              ),
              onTap: () => _openCashVoucher(3),
            ),
            Gap(24.h),
            AccountingSectionHeader(
              accent: GeneralJournalCardWidget.accent,
              title: _t(
                'اليومية العامة (الأستاذ العام)',
                'General Journal (General Ledger)',
              ),
              subtitle: _t(
                'تحرير السندات والقيود اليومية داخل التطبيق',
                'Edit vouchers and journal entries in-app',
              ),
              badge: _t('2 خدمات', '2 Services'),
            ),
            Gap(12.h),
            GeneralJournalCardWidget(onTap: _openGeneralJournal),
            Gap(12.h),
            InAppPageCardWidget(
              accent: const Color(0xFF0F766E),
              icon: Icons.swap_horiz_rounded,
              title: _t(
                'المعاملات المالية للعملاء والموردين',
                'Financial Transactions for Customers/Suppliers',
              ),
              subtitle: _t(
                'حركة العملاء والموردين المالية',
                'Customer & supplier money movements',
              ),
              onTap: () => _openWebPage(
                InAppWebLinks.customersSuppliersTransactions,
                _t(
                  'المعاملات المالية للعملاء والموردين',
                  'Financial Transactions for Customers/Suppliers',
                ),
              ),
            ),
            if (showTax) Gap(24.h),
          ],

          if (showTax) ...[
            AccountingSectionHeader(
              accent: const Color(0xFF7C3AED),
              title: _t('الضرائب والزكاة والمعايير', 'Tax, Zakat & Compliance'),
              subtitle: _t(
                'الإقرارات، الفاتورة الضريبية، التسويات و IFRS 16',
                'VAT returns, tax invoice, adjustments & IFRS 16',
              ),
              badge: _t('5 خدمات', '5 Services'),
            ),
            Gap(12.h),
            TaxReturnsCardWidget(onTap: _openVatReturns),
            Gap(14.h),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildComplianceCard(
                    context,
                    accent: const Color(0xFF0F766E),
                    icon: Icons.receipt_long_rounded,
                    title: _t('الفاتورة الضريبية', 'Tax Invoice'),
                    subtitle: _t(
                      'عرض الفاتورة داخل التطبيق',
                      'View e-invoice in-app',
                    ),
                    actionLabel: _t('فتح', 'Open'),
                    onTap: _openTaxInvoice,
                  ),
                ),
                Gap(12.w),
                Expanded(
                  child: _buildComplianceCard(
                    context,
                    accent: const Color(0xFF4F46E5),
                    icon: Icons.tune_rounded,
                    title: AppLocaleKey.taxAdjustments.tr(),
                    subtitle: _t(
                      'تسويات وقيود الضرائب',
                      'Manage tax adjustments',
                    ),
                    actionLabel: AppLocaleKey.newBtn.tr(),
                    onTap: () => NewEntryBottomSheetWidget.show(
                      context,
                      AppLocaleKey.taxAdjustments.tr(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Gap(12.h),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildComplianceCard(
                    context,
                    accent: const Color(0xFFD97706),
                    icon: Icons.domain_verification_rounded,
                    title: AppLocaleKey.ifrs16Asset.tr(),
                    subtitle: _t(
                      'عقود الإيجار والأصول',
                      'Lease assets & contracts',
                    ),
                    actionLabel: AppLocaleKey.newBtn.tr(),
                    onTap: () => NewEntryBottomSheetWidget.show(
                      context,
                      AppLocaleKey.ifrs16Asset.tr(),
                    ),
                  ),
                ),
                Gap(12.w),
                Expanded(
                  child: _buildComplianceCard(
                    context,
                    accent: const Color(0xFF059669),
                    icon: Icons.volunteer_activism_rounded,
                    title: AppLocaleKey.zakatLabel.tr(),
                    subtitle: _t(
                      'إدخالات وحسابات الزكاة',
                      'Zakat entries & filing',
                    ),
                    actionLabel: AppLocaleKey.newBtn.tr(),
                    onTap: () => NewEntryBottomSheetWidget.show(
                      context,
                      AppLocaleKey.zakatLabel.tr(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ],
        ],
      ),
    );
  }

  Widget _buildDashboardFilterBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = <({int id, String label, IconData icon, Color color})>[
      (
        id: 0,
        label: _t('الكل', 'All'),
        icon: Icons.apps_rounded,
        color: const Color(0xFF2563EB),
      ),
      (
        id: 1,
        label: _t('المبيعات والمشتريات', 'Sales & Purchases'),
        icon: Icons.trending_up_rounded,
        color: const Color(0xFF0284C7),
      ),
      (
        id: 2,
        label: _t('البنوك والخزينة', 'Banking & Cash'),
        icon: Icons.account_balance_wallet_rounded,
        color: const Color(0xFF0D9488),
      ),
      (
        id: 3,
        label: _t('السندات والقيود', 'Vouchers & Journal'),
        icon: Icons.receipt_long_rounded,
        color: const Color(0xFFD97706),
      ),
      (
        id: 4,
        label: _t('الضرائب والزكاة', 'Tax & Zakat'),
        icon: Icons.verified_user_rounded,
        color: const Color(0xFF7C3AED),
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Gap(8.w),
            Builder(
              builder: (_) {
                final item = items[i];
                final selected = _dashboardFilter == item.id;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => setState(() => _dashboardFilter = item.id),
                    borderRadius: BorderRadius.circular(12.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? item.color
                            : AppColor.cardColor(context),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: selected
                              ? item.color
                              : AppColor.borderColor(context).withValues(
                                  alpha: isDark ? 0.75 : 0.9,
                                ),
                        ),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: item.color.withValues(alpha: 0.25),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 14.r,
                            color: selected ? Colors.white : item.color,
                          ),
                          Gap(6.w),
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColor.titleFormFiledColor(context),
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildComplianceCard(
    BuildContext context, {
    required Color accent,
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);
    final border = AppColor.borderColor(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: border.withValues(alpha: isDark ? 0.75 : 0.9),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF0F172A,
            ).withValues(alpha: isDark ? 0.22 : 0.055),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: accent.withValues(alpha: 0.08),
          highlightColor: accent.withValues(alpha: 0.04),
          child: Padding(
            padding: EdgeInsets.all(14.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AccountingIconTile(
                          accent: accent,
                          icon: icon,
                          size: 38,
                        ),
                        Icon(
                          _isAr
                              ? Icons.arrow_back_ios_new_rounded
                              : Icons.arrow_forward_ios_rounded,
                          size: 13.r,
                          color: muted,
                        ),
                      ],
                    ),
                    Gap(12.h),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                        fontFamily: 'Tajawal',
                        height: 1.25,
                      ),
                    ),
                    Gap(4.h),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        color: muted,
                        fontFamily: 'Tajawal',
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: AccountingOutlineButton(
                    label: actionLabel,
                    accent: accent,
                    expand: true,
                    onTap: onTap,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
