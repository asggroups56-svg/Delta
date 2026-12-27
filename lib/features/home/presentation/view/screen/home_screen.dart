import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/navigator_methods.dart';
import 'package:my_template/features/auth/presentation/view/cubit/auth_cubit.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_cubit.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_state.dart';
import 'package:my_template/features/knowledge/presentation/view/screen/knowledge_screen.dart';
import 'package:my_template/features/home/presentation/view/widget/ai_chat_bottom_sheet_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/ai_fab_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/annual_financial_overview_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/dashboard_top_header_widget.dart';
import 'package:my_template/features/home/presentation/view/widget/delta_welcome_banner_widget.dart';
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
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. الهيدر
              BlocBuilder<CompanyCubit, CompanyState>(
                builder: (context, state) {
                  final company = state.status.isSuccess
                      ? state.status.data?.first
                      : null;
                  final companyName = company?.companyName?.trim();
                  return DashboardTopHeaderWidget(
                    title: AppLocaleKey.dashboardLabel.tr(),
                    subtitle: (companyName != null && companyName.isNotEmpty)
                        ? companyName
                        : 'Delta ERP Enterprise',
                    onToggleLanguage: _toggleLanguage,
                    onOpenDrawer: () =>
                        _scaffoldKey.currentState?.openDrawer(),
                  );
                },
              ),

              Gap(10.h),

              // 2. بطاقة الترحيب
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: const DeltaWelcomeBannerWidget(),
              ),
              Gap(20.h),
              // 4. النظرة المالية السنوية
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: const AnnualFinancialOverviewWidget(),
              ),
              Gap(20.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Material(
                  color: AppColor.cardColor(context),
                  borderRadius: BorderRadius.circular(14.r),
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const KnowledgeScreen(),
                      ),
                    ),
                    borderRadius: BorderRadius.circular(14.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: AppColor.borderColor(context).withValues(
                            alpha: 0.75,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44.r,
                            height: 44.r,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF0F766E),
                                  const Color(0xFF0D9488),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12.r),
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
                                Text(
                                  context.locale.languageCode == 'ar'
                                      ? 'الشجرات المحاسبية'
                                      : 'Accounting Trees',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.w800,
                                    color: AppColor.titleFormFiledColor(context),
                                    fontFamily: 'Tajawal',
                                  ),
                                ),
                                Gap(2.h),
                                Text(
                                  context.locale.languageCode == 'ar'
                                      ? 'شجرة الحسابات • الأكواد المساعدة • مراكز التكلفة'
                                      : 'Chart of Accounts • Assistant Codes • Cost Centers',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColor.darkTextColor(context),
                                    fontFamily: 'Tajawal',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Gap(8.w),
                          Icon(
                            context.locale.languageCode == 'ar'
                                ? Icons.arrow_back_ios_new_rounded
                                : Icons.arrow_forward_ios_rounded,
                            size: 14.r,
                            color: AppColor.darkTextColor(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Gap(widget.embeddedInShell ? 110.h : 90.h),
            ],
          ),
        ),
      ),
    );
  }
}