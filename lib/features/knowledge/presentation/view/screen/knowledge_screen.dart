import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/features/lookup/presentation/widgets/accounts_tree_section.dart';
import 'package:my_template/features/lookup/presentation/widgets/assistant_codes_tree_section.dart';
import 'package:my_template/features/lookup/presentation/widgets/cost_centers_tree_section.dart';

/// The accounting knowledge workspace.
///
/// Holds the three reference trees that used to live on the accounts page:
/// the chart of accounts, the assistant codes and the cost centers. Each tree
/// loads lazily, keeps its own search/filter state and exposes a fold control
/// so the page can expand or collapse everything at once.
class KnowledgeScreen extends StatefulWidget {
  final int? initialTree;

  const KnowledgeScreen({super.key, this.initialTree});

  @override
  State<KnowledgeScreen> createState() => _KnowledgeScreenState();
}

class _KnowledgeScreenState extends State<KnowledgeScreen> {
  final GlobalKey<AccountsTreeSectionState> _accountsTreeKey =
      GlobalKey<AccountsTreeSectionState>();
  final GlobalKey<AssistantCodesTreeSectionState> _assistantTreeKey =
      GlobalKey<AssistantCodesTreeSectionState>();
  final GlobalKey<CostCentersTreeSectionState> _costCentersTreeKey =
      GlobalKey<CostCentersTreeSectionState>();

  bool _accountsOpen = false;
  bool _assistantOpen = false;
  bool _costCentersOpen = false;

  bool get _anyTreeOpen => _accountsOpen || _assistantOpen || _costCentersOpen;
  bool get _isAr => context.locale.languageCode == 'ar';
  String _t(String ar, String en) => _isAr ? ar : en;

  Future<void> _toggleLanguage() async {
    if (_isAr) {
      await context.setLocale(const Locale('en'));
    } else {
      await context.setLocale(const Locale('ar'));
    }
    if (mounted) setState(() {});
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

  void _openAccounts() {
    _accountsTreeKey.currentState?.setSectionOpen(true);
    if (!_accountsOpen) setState(() => _accountsOpen = true);
  }

  void _openAssistant() {
    _assistantTreeKey.currentState?.setSectionOpen(true);
    if (!_assistantOpen) setState(() => _assistantOpen = true);
  }

  void _openCostCenters() {
    _costCentersTreeKey.currentState?.setSectionOpen(true);
    if (!_costCentersOpen) setState(() => _costCentersOpen = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffoldColor(context),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopBar(context),
              Gap(16.h),
              if (widget.initialTree == null || widget.initialTree == 0)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: AccountsTreeSection(
                    key: _accountsTreeKey,
                    autoLoad: widget.initialTree == 0,
                    initiallyOpen: widget.initialTree == 0,
                    onSectionOpenChanged: (open) {
                      if (_accountsOpen != open) {
                        setState(() => _accountsOpen = open);
                      }
                    },
                  ),
                ),
              if (widget.initialTree == null) Gap(12.h),
              if (widget.initialTree == null || widget.initialTree == 1)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: AssistantCodesTreeSection(
                    key: _assistantTreeKey,
                    autoLoad: widget.initialTree == 1,
                    initiallyOpen: widget.initialTree == 1,
                    onSectionOpenChanged: (open) {
                      if (_assistantOpen != open) {
                        setState(() => _assistantOpen = open);
                      }
                    },
                  ),
                ),
              if (widget.initialTree == null) Gap(12.h),
              if (widget.initialTree == null || widget.initialTree == 2)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: CostCentersTreeSection(
                    key: _costCentersTreeKey,
                    autoLoad: widget.initialTree == 2,
                    initiallyOpen: widget.initialTree == 2,
                    onSectionOpenChanged: (open) {
                      if (_costCentersOpen != open) {
                        setState(() => _costCentersOpen = open);
                      }
                    },
                  ),
                ),
              Gap(110.h),
            ],
          ),
        ),
      ),
    );
  }

  // ── Top bar ───────────────────────────────────────────────────────────────

  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
      decoration: BoxDecoration(
        color: AppColor.scaffoldColor(context),
        border: Border(
          bottom: BorderSide(color: AppColor.borderColor(context), width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: AppColor.erpGreen(context).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: AppColor.erpGreen(context).withValues(alpha: 0.35),
              ),
            ),
            child: Icon(
              Icons.account_tree_rounded,
              size: 19.r,
              color: AppColor.erpGreen(context),
            ),
          ),
          Gap(11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _t('الشجرات', 'Trees'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14.5.sp,
                    color: AppColor.titleFormFiledColor(context),
                    letterSpacing: -0.2,
                  ),
                ),
                Gap(2.h),
                Row(
                  children: [
                    Container(
                      width: 5.r,
                      height: 5.r,
                      decoration: const BoxDecoration(
                        color: AppColor.emeraldTeal,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Gap(5.w),
                    Expanded(
                      child: Text(
                        _t(
                          'الشجرات المحاسبية ومراجع الحسابات',
                          'Accounting trees & account references',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColor.darkTextColor(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Gap(8.w),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _toggleLanguage,
              borderRadius: BorderRadius.circular(10.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 7.h),
                decoration: BoxDecoration(
                  color: AppColor.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColor.borderColor(context)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.language_rounded,
                      size: 14,
                      color: AppColor.erpGreen(context),
                    ),
                    Gap(4.w),
                    Text(
                      AppLocaleKey.langSwitchShort.tr(),
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColor.titleFormFiledColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (Navigator.of(context).canPop()) ...[
            Gap(8.w),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                borderRadius: BorderRadius.circular(10.r),
                child: Container(
                  width: 38.r,
                  height: 38.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColor.cardSurfaceColor(context),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: AppColor.borderColor(context)),
                  ),
                  child: Icon(
                    _isAr
                        ? Icons.arrow_forward_ios_rounded
                        : Icons.arrow_back_ios_new_rounded,
                    size: 15.r,
                    color: AppColor.titleFormFiledColor(context),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Hero ──────────────────────────────────────────────────────────────────

  Widget _buildTreesHero(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF062F2B), Color(0xFF0F766E), Color(0xFF0D9488)],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF0F766E,
            ).withValues(alpha: isDark ? 0.38 : 0.24),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -28.r,
            right: -18.w,
            child: Container(
              width: 96.r,
              height: 96.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -36.r,
            left: 38.w,
            child: Container(
              width: 78.r,
              height: 78.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(15.w, 15.h, 13.w, 15.h),
            child: Row(
              children: [
                Container(
                  width: 46.r,
                  height: 46.r,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.20),
                    ),
                  ),
                  child: Icon(
                    Icons.account_tree_rounded,
                    size: 22.r,
                    color: Colors.white,
                  ),
                ),
                Gap(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              _t('الشجرات المحاسبية', 'Accounting trees'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -0.3,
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
                              ),
                            ),
                          ),
                        ],
                      ),
                      Gap(4.h),
                      Text(
                        _t(
                          'الحسابات · الأكواد المساعدة · مراكز التكلفة',
                          'Accounts · assistant codes · cost centers',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.72),
                          height: 1.35,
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
                    ? _t('لم الكل', 'Collapse')
                    : _t('فتح الكل', 'Expand'),
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Quick access ──────────────────────────────────────────────────────────

  Widget _buildQuickAccess(BuildContext context) {
    final items = <_QuickAccessItem>[
      _QuickAccessItem(
        label: _t('شجرة الحسابات', 'Chart of accounts'),
        icon: Icons.account_tree_rounded,
        color: const Color(0xFF4F46E5),
        open: _accountsOpen,
        onTap: _openAccounts,
      ),
      _QuickAccessItem(
        label: _t('الأكواد المساعدة', 'Assistant codes'),
        icon: Icons.qr_code_2_rounded,
        color: const Color(0xFFD97706),
        open: _assistantOpen,
        onTap: _openAssistant,
      ),
      _QuickAccessItem(
        label: _t('مراكز التكلفة', 'Cost centers'),
        icon: Icons.hub_rounded,
        color: const Color(0xFF059669),
        open: _costCentersOpen,
        onTap: _openCostCenters,
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Gap(8.w),
            _buildQuickAccessTile(items[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickAccessTile(_QuickAccessItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: item.open
                ? item.color.withValues(alpha: isDark ? 0.18 : 0.10)
                : AppColor.cardColor(context),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: item.open
                  ? item.color.withValues(alpha: 0.5)
                  : AppColor.borderColor(
                      context,
                    ).withValues(alpha: isDark ? 0.7 : 0.85),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, size: 16.r, color: item.color),
              Gap(8.w),
              Text(
                item.label,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                  color: item.open
                      ? item.color
                      : AppColor.titleFormFiledColor(context),
                ),
              ),
              Gap(6.w),
              Icon(
                item.open
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 16.r,
                color: item.color,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHint(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFF2563EB).withValues(alpha: isDark ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: const Color(0xFF2563EB).withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.tips_and_updates_rounded,
            size: 16.r,
            color: const Color(0xFF2563EB),
          ),
          Gap(8.w),
          Expanded(
            child: Text(
              _t(
                'افتح أي شجرة لعرض فروعها، واستخدم البحث للوصول السريع إلى أي حساب أو كود.',
                'Open a tree to reveal its branches, and search to jump straight to any account or code.',
              ),
              style: TextStyle(
                fontSize: 9.5.sp,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: AppColor.titleFormFiledColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessItem {
  const _QuickAccessItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.open,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool open;
  final VoidCallback onTap;
}
