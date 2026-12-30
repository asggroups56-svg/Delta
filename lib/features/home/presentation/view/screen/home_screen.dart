import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/navigator_methods.dart';
import 'package:my_template/features/auth/presentation/view/cubit/auth_cubit.dart';
import 'package:my_template/features/company/data/models/company_profile_data.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_cubit.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_state.dart';
import 'package:my_template/features/company/presentation/view/screen/company_profile_screen.dart';
import 'package:my_template/features/company/presentation/view/widget/company_identity_card.dart';
import 'package:my_template/features/home/data/repository/home_repo.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_cubit.dart';
import 'package:my_template/features/home/presentation/view/cubit/home_dashboard_state.dart';
import 'package:my_template/features/home/presentation/view/widget/home_dashboard_format.dart';
import 'package:my_template/features/knowledge/presentation/view/screen/knowledge_screen.dart';
import 'package:my_template/features/home/presentation/view/widget/ai_chat_bottom_sheet_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/ai_fab_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/side_drawer_widget.dart';
class HomeScreen extends StatefulWidget {
  final bool embeddedInShell;
  final VoidCallback? onAiTap;
  final VoidCallback? onToggleLanguage;
  const HomeScreen({
    super.key,
    this.embeddedInShell = false,
    this.onAiTap,
    this.onToggleLanguage,
  });
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final HomeDashboardCubit _dashboardCubit;
  int _selectedChartTab = 0;
  int _selectedMonthIndex = DateTime.now().month - 1;

  @override
  void initState() {
    super.initState();
    _dashboardCubit = HomeDashboardCubit(sl<HomeRepo>())..load();
  }

  @override
  void dispose() {
    _dashboardCubit.close();
    super.dispose();
  }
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

  void _openCompanyProfile() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CompanyProfileScreen(onToggleLanguage: _toggleLanguage),
      ),
    );
  }

  void _openAiChat() {
    if (widget.onAiTap != null) {
      widget.onAiTap!();
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AiChatBottomSheetWidget(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColor.scaffoldColor(context),
      drawer: widget.embeddedInShell
          ? null
          : SideDrawerWidget(
              onTap: _logout,
              openAiChatTap: () {
                Navigator.pop(context);
                _openAiChat();
              },
            ),
      floatingActionButton: widget.embeddedInShell ? null : const AiFabWidget(),
      body: SafeArea(
        child: BlocProvider<HomeDashboardCubit>.value(
          value: _dashboardCubit,
          child: BlocBuilder<HomeDashboardCubit, HomeDashboardState>(
            builder: (context, dashState) {
              return RefreshIndicator(
                color: AppColor.primaryColor(context),
                onRefresh: () => _dashboardCubit.load(forceRefresh: true),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              // 1. الهيدر + المركز المالي الفوري (مطابق للتصميم المرفق)
              BlocBuilder<CompanyCubit, CompanyState>(
                builder: (context, state) {
                  final company = state.status.isSuccess
                      ? state.status.data?.first
                      : null;
                  final companyName = company?.companyName?.trim();
                  final isAr = context.locale.languageCode == 'ar';
                  final dateStr = DateFormat(
                    'd MMMM yyyy',
                    isAr ? 'ar' : 'en',
                  ).format(DateTime.now());
                  final initialLetter =
                      (companyName != null && companyName.isNotEmpty)
                      ? companyName.characters.first.toUpperCase()
                      : 'A';

                  return Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 0),
                    child: Column(
                      children: [
                      
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: _openCompanyProfile,
                                borderRadius: BorderRadius.circular(14.r),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 2.h),
                                  child: Row(
                                    children: [
                                      Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Container(
                                            width: 42.r,
                                            height: 42.r,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: AppColor.primaryColor(
                                                context,
                                              ).withValues(alpha: 0.15),
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                              border: Border.all(
                                                color: AppColor.primaryColor(
                                                  context,
                                                ).withValues(alpha: 0.3),
                                              ),
                                            ),
                                            child: Text(
                                              initialLetter,
                                              style: TextStyle(
                                                fontSize: 17.sp,
                                                fontWeight: FontWeight.w800,
                                                color: AppColor.primaryColor(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ),
                                          PositionedDirectional(
                                            bottom: -2.r,
                                            end: -2.r,
                                            child: Container(
                                              width: 11.r,
                                              height: 11.r,
                                              decoration: BoxDecoration(
                                                color: AppColor.erpGreen(
                                                  context,
                                                ),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: AppColor.cardColor(
                                                    context,
                                                  ),
                                                  width: 2,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Gap(12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              (companyName != null &&
                                                      companyName.isNotEmpty)
                                                  ? companyName
                                                  : AppLocaleKey.dashboardLabel
                                                        .tr(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 15.5.sp,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                    AppColor.titleFormFiledColor(
                                                      context,
                                                    ),
                                              ),
                                            ),
                                            Gap(2.h),
                                            Text(
                                              isAr
                                                  ? 'النظام متصل • $dateStr'
                                                  : 'System Online • $dateStr',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.5.sp,
                                                fontWeight: FontWeight.w600,
                                                color: AppColor.erpGreen(
                                                  context,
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
                            ),
                            Gap(6.w),
                            InkWell(
                              onTap: _logout,
                              borderRadius: BorderRadius.circular(12.r),
                              child: Container(
                                width: 40.r,
                                height: 40.r,
                                decoration: BoxDecoration(
                                  color: Colors.redAccent.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12.r),
                                  
                                  border: Border.all(
                                    color: AppColor.borderColor(context),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.logout_rounded,
                                  size: 20.r,
                                  color:Colors.redAccent,
                                ),
                              ),
                            ),
                          // const ErpThemeToggleButton(),
                            Gap(6.w),
                            InkWell(
                              onTap:(){},
                              borderRadius: BorderRadius.circular(12.r),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 40.r,
                                    height: 40.r,
                                    decoration: BoxDecoration(
                                      color: AppColor.cardColor(context),
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: AppColor.borderColor(context),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.notifications_none_rounded,
                                      size: 20.r,
                                      color: AppColor.titleFormFiledColor(
                                        context,
                                      ),
                                    ),
                                  ),
                                  PositionedDirectional(
                                    top: -4.r,
                                    end: -4.r,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 5.w,
                                        vertical: 1.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColor.erpRed(context),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '1',
                                        style: TextStyle(
                                          fontSize: 9.5.sp,
                                          fontWeight: FontWeight.w800,
                                          color: AppColor.buttonTextColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Gap(6.w),
                            
                          ],
                        ),
                        Gap(14.h),
                        GestureDetector(
                          onTap: _openCompanyProfile,
                          child: const CompanyIdentityCard(
                            data: CompanyProfileData.mock,
                          ),
                        ),
                        Gap(14.h),
                        _buildInstantFinancialCenterCard(
                          context,
                          company,
                          dashState,
                        ),
                      ],
                    ),
                  );
                },
              ),
              Gap(16.h),
              // 3. تحليل الأداء الشهري
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: _buildMonthlyPerformanceCard(context, dashState),
              ),
              Gap(20.h),
              // 3. الشجرات المحاسبية (وصول سريع)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.locale.languageCode == 'ar'
                          ? 'الشجرات المحاسبية'
                          : 'Accounting Trees',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColor.titleFormFiledColor(context),
                      ),
                    ),
                    Text(
                      context.locale.languageCode == 'ar'
                          ? 'وصول سريع'
                          : 'Quick Access',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColor.darkTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              Gap(12.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    _buildTreeQuickCard(
                      context,
                      icon: Icons.account_tree_rounded,
                      color: AppColor.primaryColor(context),
                      title: context.locale.languageCode == 'ar'
                          ? 'شجرة الحسابات'
                          : 'Chart of Accounts',
                      treeIndex: 0,
                    ),
                    Gap(10.w),
                    _buildTreeQuickCard(
                      context,
                      icon: Icons.qr_code_2_rounded,
                      color: AppColor.erpGreen(context),
                      title: context.locale.languageCode == 'ar'
                          ? 'الأكواد المساعدة'
                          : 'Assistant Codes',
                      treeIndex: 1,
                    ),
                    Gap(10.w),
                    _buildTreeQuickCard(
                      context,
                      icon: Icons.hub_rounded,
                      color: AppColor.erpAmber(context),
                      title: context.locale.languageCode == 'ar'
                          ? 'مراكز التكلفة'
                          : 'Cost Centers',
                      treeIndex: 2,
                    ),
                  ],
                ),
              ),
              Gap(20.h),
              // 4. بيانات المنشأة
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: _buildCompanyProfileCard(context),
              ),
              Gap(widget.embeddedInShell ? 110.h : 90.h),
            ],
          ),
        ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyProfileCard(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    final accent = AppColor.primaryColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: AppColor.cardColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(color: AppColor.borderColor(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openCompanyProfile,
        splashColor: accent.withValues(alpha: 0.08),
        highlightColor: accent.withValues(alpha: 0.04),
        child: Container(
          decoration: isDark
              ? null
              : BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.titleFormFiledColor(
                        context,
                      ).withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          child: Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: accent.withValues(alpha: 0.25)),
                ),
                child: Icon(
                  Icons.apartment_rounded,
                  size: 22.r,
                  color: accent,
                ),
              ),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocaleKey.erpCompanyProfileTitle.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColor.titleFormFiledColor(context),
                      ),
                    ),
                    Gap(3.h),
                    Text(
                      AppLocaleKey.erpCompanyProfileSubtitle.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColor.darkTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              Gap(10.w),
              Container(
                width: 30.r,
                height: 30.r,
                decoration: BoxDecoration(
                  color: AppColor.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(9.r),
                  border: Border.all(color: AppColor.borderColor(context)),
                ),
                child: Icon(
                  isAr
                      ? Icons.arrow_back_ios_new_rounded
                      : Icons.arrow_forward_ios_rounded,
                  size: 13.r,
                  color: AppColor.darkTextColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstantFinancialCenterCard(
    BuildContext context,
    dynamic company,
    HomeDashboardState dashState,
  ) {
    final isAr = context.locale.languageCode == 'ar';
    final journalConfig = company?.deltaconfig ?? '1';
    final isJrlUpdated = company?.jrlUpdate == 1;
    final metrics = dashState.metrics;
    final netSalesText = metrics != null
        ? '${HomeDashboardFormat.moneyFull(metrics.totalNetSales, isArabic: isAr)} '
        : (dashState.isLoading ? '... ' : '— ');
    final bestMonth = metrics?.bestSalesMonth;
    final bestMonthText = bestMonth != null
        ? (isAr
              ? 'أفضل شهر: ${HomeDashboardFormat.monthLong(bestMonth.monthNumber, isArabic: true)}'
              : 'Best: ${HomeDashboardFormat.monthLong(bestMonth.monthNumber, isArabic: false)}')
        : (dashState.isLoading
              ? (isAr ? 'جاري التحميل...' : 'Loading...')
              : (isAr ? 'لا توجد بيانات' : 'No data'));
    final netCashFlowText = metrics != null
        ? '${HomeDashboardFormat.moneyFull(metrics.netCashFlow, isArabic: isAr)} '
        : (dashState.isLoading ? '... ' : '— ');
    final flowStatusText = metrics != null
        ? (metrics.netCashFlow >= 0
              ? (isAr ? 'تدفق إيجابي مستقر' : 'Stable positive flow')
              : (isAr ? 'تدفق سلبي يحتاج متابعة' : 'Negative cash flow'))
        : (dashState.isLoading
              ? (isAr ? 'جاري التحميل...' : 'Loading...')
              : (isAr ? 'لا توجد بيانات' : 'No data'));

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColor.borderColor(context)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColor.titleFormFiledColor(
                    context,
                  ).withValues(alpha: 0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isAr ? 'المركز المالي الفوري' : 'Instant Financial Center',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColor.darkTextColor(context),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColor.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6.r,
                      height: 6.r,
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor(context),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Gap(6.w),
                    Text(
                      isAr
                          ? 'اليومية: $journalConfig (${isJrlUpdated ? 'محدثة' : 'قيد التحديث'})'
                          : 'Journal: $journalConfig (${isJrlUpdated ? 'Updated' : 'Pending'})',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColor.titleFormFiledColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gap(12.h),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: AppColor.cardSurfaceColor(context),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: AppColor.borderColor(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAr ? 'إجمالي صافي المبيعات' : 'Total Net Sales',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColor.darkTextColor(context),
                        ),
                      ),
                      Gap(6.h),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: netSalesText,
                              style: AppTextStyle.bigNumber(context),
                            ),
                            TextSpan(
                              text: isAr ? 'ر.س' : 'SAR',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColor.darkTextColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Gap(6.h),
                      Row(
                        children: [
                          Icon(
                            Icons.emoji_events_rounded,
                            size: 13.r,
                            color: AppColor.primaryColor(context),
                          ),
                          Gap(4.w),
                          Expanded(
                            child: Text(
                              bestMonthText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColor.primaryColor(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Gap(10.w),
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: AppColor.erpGreen(context).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: AppColor.erpGreen(context).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAr ? 'صافي التدفق النقدي' : 'Net Cash Flow',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColor.erpGreen(context),
                        ),
                      ),
                      Gap(6.h),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: netCashFlowText,
                              style: AppTextStyle.bigNumber(
                                context,
                                color: AppColor.erpTextPrimary(context),
                              ),
                            ),
                            TextSpan(
                              text: isAr ? 'ر.س' : 'SAR',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColor.erpGreen(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Gap(6.h),
                      Text(
                        flowStatusText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColor.erpGreen(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyPerformanceCard(
    BuildContext context,
    HomeDashboardState dashState,
  ) {
    final isAr = context.locale.languageCode == 'ar';
    final isSales = _selectedChartTab == 0;
    final months = isAr
        ? [
            'يناير',
            'فبراير',
            'مارس',
            'أبريل',
            'مايو',
            'يونيو',
            'يوليو',
            'أغسطس',
            'سبتمبر',
            'أكتوبر',
            'نوفمبر',
            'ديسمبر',
          ]
        : [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ];

    final metrics = dashState.metrics;
    final hasTabSeries = metrics != null &&
        (isSales
            ? metrics.salesMonths.length == 12
            : metrics.flowMonths.length == 12);
    final values = !hasTabSeries
        ? List<double>.filled(12, 0)
        : (isSales
              ? metrics.salesMonths.map((m) => m.netSales).toList()
              : metrics.flowMonths
                    .map((m) => m.income - m.expenses)
                    .toList());
    final maxVal = values.fold<double>(
      0,
      (prev, v) => v.abs() > prev ? v.abs() : prev,
    );
    final ratios = values
        .map(
          (v) => maxVal <= 0
              ? 0.08
              : (v.abs() / maxVal).clamp(0.08, 1.0),
        )
        .toList();

    final activeColor = isSales
        ? AppColor.primaryColor(context)
        : AppColor.erpGreen(context);
    final selectedIdx = _selectedMonthIndex.clamp(0, 11);
    final selectedMonth = months[selectedIdx];
    final selectedAmount = hasTabSeries
        ? HomeDashboardFormat.moneyFull(values[selectedIdx], isArabic: isAr)
        : '—';
    String secondarySummary;
    if (hasTabSeries) {
      if (isSales) {
        final m = metrics.salesMonths[selectedIdx];
        secondarySummary = isAr
            ? 'مبيعات ${HomeDashboardFormat.moneyCompact(m.sales, isArabic: true)} • مرتجعات ${HomeDashboardFormat.moneyCompact(m.salesReturns, isArabic: true)}'
            : 'Sales ${HomeDashboardFormat.moneyCompact(m.sales, isArabic: false)} • Returns ${HomeDashboardFormat.moneyCompact(m.salesReturns, isArabic: false)}';
      } else {
        final m = metrics.flowMonths[selectedIdx];
        secondarySummary = isAr
            ? 'إيرادات ${HomeDashboardFormat.moneyCompact(m.income, isArabic: true)} • مصروفات ${HomeDashboardFormat.moneyCompact(m.expenses, isArabic: true)}'
            : 'Income ${HomeDashboardFormat.moneyCompact(m.income, isArabic: false)} • Expenses ${HomeDashboardFormat.moneyCompact(m.expenses, isArabic: false)}';
      }
    } else if (dashState.isLoading) {
      secondarySummary = isAr ? 'جاري تحميل البيانات...' : 'Loading data...';
    } else if (dashState.errorMessage != null) {
      secondarySummary = isAr
          ? 'تعذر التحميل • اسحب للتحديث'
          : 'Load failed • Pull to refresh';
    } else {
      secondarySummary = '';
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColor.borderColor(context)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColor.titleFormFiledColor(
                    context,
                  ).withValues(alpha: 0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isAr ? 'تحليل الأداء الشهري' : 'Monthly Performance',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColor.titleFormFiledColor(context),
                ),
              ),
              Container(
                padding: EdgeInsets.all(3.r),
                decoration: BoxDecoration(
                  color: AppColor.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _selectedChartTab = 0),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSales
                              ? AppColor.primaryColor(context)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          isAr ? 'المبيعات' : 'Sales',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: isSales
                                ? AppColor.buttonTextColor(context)
                                : AppColor.darkTextColor(context),
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _selectedChartTab = 1),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: !isSales
                              ? AppColor.erpGreen(context)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          isAr ? 'التدفقات' : 'Flows',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: !isSales
                                ? AppColor.buttonTextColor(context)
                                : AppColor.darkTextColor(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gap(12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: activeColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: activeColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isAr
                      ? '$selectedMonth: $selectedAmount ر.س'
                      : '$selectedMonth: $selectedAmount SAR',
                  style: AppTextStyle.erp(
                    context: context,
                    size: 12,
                    weight: FontWeight.w800,
                    color: activeColor,
                    tabularNumbers: true,
                  ),
                ),
                Flexible(
                  child: Text(
                    secondarySummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColor.darkTextColor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (dashState.isLoading || dashState.isRefreshing) ...[
            Gap(8.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: LinearProgressIndicator(
                minHeight: 2.5.h,
                color: activeColor,
                backgroundColor: activeColor.withValues(alpha: 0.14),
              ),
            ),
          ],
          Gap(16.h),
          SizedBox(
            height: 150.h,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(months.length, (i) {
                  final isSelected = i == _selectedMonthIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMonthIndex = i),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 16.w,
                            height: (115.h * ratios[i]).clamp(8.h, 115.h),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? activeColor
                                  : AppColor.erpSurfaceHigh(context),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(6.r),
                              ),
                            ),
                          ),
                          Gap(8.h),
                          Text(
                            months[i],
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected
                                  ? activeColor
                                  : AppColor.darkTextColor(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTreeQuickCard(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required int treeIndex,
  }) {
    return Expanded(
      child: Material(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => KnowledgeScreen(initialTree: treeIndex),
            ),
          ),
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 14.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColor.borderColor(context)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(icon, size: 22.r, color: color),
                ),
                Gap(10.h),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColor.titleFormFiledColor(context),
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
