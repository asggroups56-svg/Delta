import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/in_app_web_links.dart';
import 'package:my_template/core/utils/navigator_methods.dart';
import 'package:my_template/features/auth/presentation/view/cubit/auth_cubit.dart';
import 'package:my_template/features/home/data/repository/home_repo.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_cubit.dart';
import 'package:my_template/features/home/presentation/view/widget/ai_fab_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/bank_card_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/purchases_card_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/side_drawer_accounting_widget.dart';
import 'package:my_template/features/reports/data/repository/reports_repo.dart';
import 'package:my_template/features/reports/presentation/view/screen/cash_voucher_webview_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/general_journal_webview_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/in_app_web_page_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/tax_invoice_webview_screen.dart';
import 'package:my_template/features/reports/presentation/view/screen/vat_returns_screen.dart';
enum AccountingSectionMode { all, dailyMovements, dailyInvoices }
class AccountingDashboardScreen extends StatefulWidget {
  final bool embeddedInShell;
  final VoidCallback? onToggleLanguage;
  final int initialView;
  final double initialScrollOffset;
  final AccountingSectionMode sectionMode;
  const AccountingDashboardScreen({
    super.key,
    this.embeddedInShell = false,
    this.onToggleLanguage,
    this.initialView = 0,
    this.initialScrollOffset = 0,
    this.sectionMode = AccountingSectionMode.all,
  });
  @override
  State<AccountingDashboardScreen> createState() =>
      _AccountingDashboardScreenState();
}

class _AccountingDashboardScreenState extends State<AccountingDashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late final ScrollController _scrollController;
  late final HomeDashboardCubit _dashboardCubit;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(
      initialScrollOffset: widget.initialScrollOffset,
    );
    _dashboardCubit = HomeDashboardCubit(sl<HomeRepo>())..load();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _dashboardCubit.close();
    super.dispose();
  }

  Future<void> _refreshIndicators() async {
    await _dashboardCubit.load(forceRefresh: true);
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
    return BlocProvider<HomeDashboardCubit>.value(
      value: _dashboardCubit,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColor.scaffoldColor(context),
        drawer: widget.embeddedInShell
            ? null
            : SideDrawerAccountingWidget(onTap: _logout, openAiChatTap: () {}),
        floatingActionButton: widget.embeddedInShell
            ? null
            : const AiFabWidget(),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _refreshIndicators,
            color: AppColor.primaryColor(context),
            backgroundColor: AppColor.cardColor(context),
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // DashboardTopHeaderWidget(
                  //   title: AppLocaleKey.moduleAccounting.tr(),
                  //   subtitle: _t(
                  //     'مركز المؤشرات المالية',
                  //     'Financial command center',
                  //   ),
                  //   onToggleLanguage: _toggleLanguage,
                  //   onOpenDrawer: () =>
                  //       _scaffoldKey.currentState?.openDrawer(),
                  // ),
                  // Gap(16.h),
                  // Padding(
                  //   padding: EdgeInsets.symmetric(horizontal: 16.w),
                  //   child: AccountingIndicatorsCard(
                  //     onRefresh: _refreshIndicators,
                  //   ),
                  // ),
                  Gap(16.h),
                  _buildDashboardTab(context),
                  Gap(widget.embeddedInShell ? 110.h : 80.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Module workspace (uses accounting_ui.dart) ─────────────────────────────

  Widget _buildDashboardTab(BuildContext context) {
    final showMovements =
        widget.sectionMode == AccountingSectionMode.all ||
        widget.sectionMode == AccountingSectionMode.dailyMovements;
    final showInvoices =
        widget.sectionMode == AccountingSectionMode.all ||
        widget.sectionMode == AccountingSectionMode.dailyInvoices;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.sectionMode != AccountingSectionMode.all) ...[
            _buildModeHeader(context),
            Gap(16.h),
          ],
          if (showMovements) ...[
            _buildSectionTitle(
              context,
              title: _t('إجراءات سريعة', 'Quick Actions'),
            ),
            Gap(10.h),
            _buildQuickActionsRow(context),
            Gap(20.h),

            _buildSectionTitle(
              context,
              title: _t('الوحدات الأساسية', 'Core Modules'),
            ),
            Gap(10.h),
            const PurchasesCardWidget(),
            Gap(10.h),
            const BankCardWidget(),
            Gap(14.h),
            _buildErpGroupedCard(
              context,
              items: [
                _ErpMenuItem(
                  icon: Icons.pending_actions_rounded,
                  accent: const Color(0xFF0284C7),
                  title: _t(
                    'فاتورة مبدئية بالاعتماد',
                    'Preliminary Invoice with Approval',
                  ),
                  subtitle: _t(
                    'مراجعة واعتماد الفواتير المبدئية',
                    'Review & approve preliminary invoices',
                  ),
                  onTap: () => _openWebPage(
                    InAppWebLinks.preliminaryInvoicesUnofficial,
                    _t(
                      'فاتورة مبدئية بالاعتماد',
                      'Preliminary Invoice with Approval',
                    ),
                  ),
                ),
                _ErpMenuItem(
                  icon: Icons.description_outlined,
                  accent: const Color(0xFF0891B2),
                  title: _t(
                    'الفاتورة المبدئية الغير رسمية',
                    'Unofficial Preliminary Invoice',
                  ),
                  subtitle: _t(
                    'عرض الفواتير المبدئية الغير رسمية',
                    'View unofficial preliminary invoices',
                  ),
                  onTap: () => _openWebPage(
                    InAppWebLinks.preliminaryInvoicesUnofficial,
                    _t(
                      'الفاتورة المبدئية الغير رسمية',
                      'Unofficial Preliminary Invoice',
                    ),
                  ),
                ),
              ],
            ),
            if (showInvoices) Gap(20.h),
          ],

          if (showInvoices) ...[
            _buildSectionTitle(
              context,
              title: _t('المشتريات والشركاء', 'Purchases & Partners'),
            ),
          Gap(10.h),
          _buildErpGroupedCard(
            context,
            items: [
              _ErpMenuItem(
                icon: Icons.request_quote_rounded,
                accent: const Color(0xFFDC2626),
                title: _t('المشتريات الضريبية', 'Tax Purchases'),
                subtitle: _t(
                  'فواتير المشتريات الخاضعة للضريبة',
                  'VAT purchase invoices',
                ),
                onTap: () => _openWebPage(
                  InAppWebLinks.taxPurchases,
                  _t('المشتريات الضريبية', 'Tax Purchases'),
                ),
              ),
              _ErpMenuItem(
                icon: Icons.pending_actions_rounded,
                accent: const Color(0xFF0891B2),
                title: _t('الفواتير المبدئية', 'Preliminary Invoices'),
                subtitle: _t(
                  'مراجعة الفواتير قبل الاعتماد',
                  'Draft invoices before approval',
                ),
                onTap: () => _openWebPage(
                  InAppWebLinks.preliminaryInvoices,
                  _t('الفواتير المبدئية', 'Preliminary Invoices'),
                ),
              ),
              _ErpMenuItem(
                icon: Icons.swap_horiz_rounded,
                accent: const Color(0xFF0F766E),
                title: _t(
                  "حركات الماليه للعملاء",
                  'Customers Financial Transactions',
                ),
                subtitle: _t(
                  'كشوف وحركات الأرصدة المالية',
                  'Balances & money movements',
                ),
                onTap: () => _openWebPage(
                  InAppWebLinks.customersSuppliersTransactions,
                  _t(
                    "حركات الماليه للعملاء",
                    'Customers Financial Transactions',
                  ),
                ),
              ),
              _ErpMenuItem(
                icon: Icons.local_shipping_rounded,
                accent: const Color(0xFFD97706),
                title: _t(
                  'حركة مالية للموردين',
                  'Supplier Financial Transactions',
                ),
                subtitle: _t(
                  'حركات وأرصدة الموردين المالية',
                  'Supplier balances & money movements',
                ),
                onTap: () => _openWebPage(
                  InAppWebLinks.suppliersTransactions,
                  _t(
                    'حركة مالية للموردين',
                    'Supplier Financial Transactions',
                  ),
                ),
              ),
            ],
          ),
          Gap(20.h),

          _buildSectionTitle(
            context,
            title: _t('المصروفات والضرائب', 'Expenses & Tax Compliance'),
          ),
          Gap(10.h),
          _buildErpGroupedCard(
            context,
            items: [
              _ErpMenuItem(
                icon: Icons.receipt_long_rounded,
                accent: const Color(0xFF7C3AED),
                title: _t('مصروفات خاضعة للضريبة', 'Taxable Expenses'),
                subtitle: _t(
                  'تسجيل المصروفات مع ضريبة القيمة المضافة',
                  'Record VAT-eligible expenses',
                ),
                onTap: () => _openCashVoucher(3),
              ),
              _ErpMenuItem(
                icon: Icons.verified_user_rounded,
                accent: const Color(0xFF2563EB),
                title: _t('الإقرارات الضريبية', 'VAT Returns'),
                subtitle: _t(
                  'مراجعة وتقديم الإقرارات الدورية',
                  'Review & submit periodic returns',
                ),
                onTap: _openVatReturns,
              ),
              _ErpMenuItem(
                icon: Icons.edit_document,
                accent: const Color(0xFF0D9488),
                title: _t('الإقرار الضريبي', 'VAT Return'),
                subtitle: _t(
                  'فتح وتعديل الإقرار الضريبي',
                  'Open & edit VAT return',
                ),
                onTap: () => _openWebPage(
                  InAppWebLinks.vatReturnEdit,
                  _t('الإقرار الضريبي', 'VAT Return'),
                ),
              ),
              _ErpMenuItem(
                icon: Icons.account_balance_wallet_rounded,
                accent: const Color(0xFF059669),
                title: _t('حركات السحب والإيداع', 'Withdrawals & Deposits'),
                subtitle: _t(
                  'إدارة حركات السحب والإيداع النقدي والبنكي',
                  'Manage cash & bank withdrawals and deposits',
                ),
                onTap: () => _openWebPage(
                  InAppWebLinks.withdrawDepositing,
                  _t('حركات السحب والإيداع', 'Withdrawals & Deposits'),
                ),
              ),
              _ErpMenuItem(
                icon: Icons.draw_rounded,
                accent: const Color(0xFFD97706),
                title: _t(
                  'إدارة الشيكات المنصرفة للتوقيع',
                  'Issued Checks for Signing',
                ),
                subtitle: _t(
                  'مراجعة وتوقيع الشيكات المنصرفة',
                  'Review & sign issued checks',
                ),
                onTap: () => _openWebPage(
                  InAppWebLinks.checkSigning,
                  _t(
                    'إدارة الشيكات المنصرفة للتوقيع',
                    'Issued Checks for Signing',
                  ),
                ),
              ),
              _ErpMenuItem(
                icon: Icons.menu_book_rounded,
                accent: const Color(0xFF2563EB),
                title: _t(
                  'اليومية العامة بالاعتماد',
                  'General Journal with Approval',
                ),
                subtitle: _t(
                  'تحرير واعتماد قيود اليومية العامة',
                  'Edit & approve general journal entries',
                ),
                onTap: () => _openWebPage(
                  InAppWebLinks.generalJournalWithApproval,
                  _t(
                    'اليومية العامة بالاعتماد',
                    'General Journal with Approval',
                  ),
                ),
              ),
              _ErpMenuItem(
                icon: Icons.south_west_rounded,
                accent: const Color(0xFF059669),
                title: _t(
                  'سندات القبض بمراكز بالاعتماد',
                  'Receipt Vouchers (Cost Centers) with Approval',
                ),
                subtitle: _t(
                  'سندات القبض المرتبطة بمراكز التكلفة والاعتماد',
                  'Cost-center receipt vouchers with approval',
                ),
                onTap: () => _openWebPage(
                  InAppWebLinks.receiptVoucherWithApproval,
                  _t(
                    'سندات القبض بمراكز بالاعتماد',
                    'Receipt Vouchers (Cost Centers) with Approval',
                  ),
                ),
              ),
              _ErpMenuItem(
                icon: Icons.north_east_rounded,
                accent: const Color(0xFFD97706),
                title: _t(
                  'سندات الدفع بمراكز بالاعتماد',
                  'Payment Vouchers (Cost Centers) with Approval',
                ),
                subtitle: _t(
                  'سندات الدفع المرتبطة بمراكز التكلفة والاعتماد',
                  'Cost-center payment vouchers with approval',
                ),
                onTap: () => _openWebPage(
                  InAppWebLinks.paymentVoucherWithApproval,
                  _t(
                    'سندات الدفع بمراكز بالاعتماد',
                    'Payment Vouchers (Cost Centers) with Approval',
                  ),
                ),
              ),
            ],
          ),
          ],
        ],
      ),
    );
  }

  Widget _buildModeHeader(BuildContext context) {
    final isMovements =
        widget.sectionMode == AccountingSectionMode.dailyMovements;
    final primary = AppColor.primaryColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColor.borderColor(context).withValues(
            alpha: isDark ? 0.6 : 0.85,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: isDark ? 0.18 : 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              isMovements
                  ? Icons.account_balance_wallet_rounded
                  : Icons.receipt_long_rounded,
              size: 21.r,
              color: primary,
            ),
          ),
          Gap(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMovements
                      ? _t('الحركة اليومية', 'Daily Movements')
                      : _t('الفواتير اليومية', 'Daily Invoices'),
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColor.titleFormFiledColor(context),
                    fontFamily: 'Tajawal',
                  ),
                ),
                Gap(2.h),
                Text(
                  isMovements
                      ? _t(
                          'الإجراءات السريعة، المشتريات، والبنوك',
                          'Quick actions, purchases & banking',
                        )
                      : _t(
                          'المشتريات، الشركاء، المصروفات، والضرائب',
                          'Purchases, partners, expenses & tax',
                        ),
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColor.darkTextColor(context),
                    fontFamily: 'Tajawal',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = AppColor.borderColor(context);
    final actions = [
      (
        icon: Icons.south_west_rounded,
        color: const Color(0xFF059669),
        label: _t('سند قبض', 'Receipt'),
        onTap: () => _openCashVoucher(1),
      ),
      (
        icon: Icons.north_east_rounded,
        color: const Color(0xFFD97706),
        label: _t('سند دفع', 'Payment'),
        onTap: () => _openCashVoucher(2),
      ),
      (
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF2563EB),
        label: _t('قيد يومية', 'Journal'),
        onTap: _openGeneralJournal,
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: border.withValues(alpha: isDark ? 0.65 : 0.8),
        ),
      ),
      child: Row(
        children: actions.map((item) {
          return Expanded(
            child: InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 4.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        color: item.color.withValues(
                          alpha: isDark ? 0.18 : 0.1,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(item.icon, size: 20.r, color: item.color),
                    ),
                    Gap(8.h),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColor.titleFormFiledColor(context),
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context, {
    required String title,
  }) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 13.5.sp,
        fontWeight: FontWeight.w800,
        color: AppColor.darkTextColor(context),
        fontFamily: 'Tajawal',
        letterSpacing: 0.1,
      ),
    );
  }

  Widget _buildErpGroupedCard(
    BuildContext context, {
    required List<_ErpMenuItem> items,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = AppColor.borderColor(context);
    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: border.withValues(alpha: isDark ? 0.65 : 0.8),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 62.w,
                color: border.withValues(alpha: isDark ? 0.4 : 0.55),
              ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: items[i].onTap,
                splashColor: items[i].accent.withValues(alpha: 0.08),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 13.h,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38.r,
                        height: 38.r,
                        decoration: BoxDecoration(
                          color: items[i].accent.withValues(
                            alpha: isDark ? 0.18 : 0.1,
                          ),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(
                          items[i].icon,
                          size: 19.r,
                          color: items[i].accent,
                        ),
                      ),
                      Gap(12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              items[i].title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                                color: foreground,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                            Gap(2.h),
                            Text(
                              items[i].subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w500,
                                color: muted,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Gap(8.w),
                      Icon(
                        _isAr
                            ? Icons.arrow_back_ios_new_rounded
                            : Icons.arrow_forward_ios_rounded,
                        size: 13.r,
                        color: muted.withValues(alpha: 0.55),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ErpMenuItem {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ErpMenuItem({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}
