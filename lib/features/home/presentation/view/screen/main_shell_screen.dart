// ignore: deprecated_member_use
import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/services/app_update_service.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_cubit.dart';
import 'package:my_template/features/daily_invoices/presentation/view/screen/daily_invoices_screen.dart';
import 'package:my_template/features/daily_movement/presentation/view/screen/daily_movement_screen.dart';
import 'package:my_template/features/home/presentation/view/screen/home_screen.dart';
import 'package:my_template/features/home/presentation/view/screen/periodic_preparation_screen.dart';
import 'package:my_template/features/home/presentation/view/widget/ai_chat_bottom_sheet_widget.dart';
import 'package:my_template/features/reports/presentation/view/screen/reports_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  // The Home cubit is created once and owned by this State, so toggling the
  // language never recreates providers / subtrees (and their running
  // animations).
  CompanyCubit? _homeCompanyCubit;
  String? _languageCode;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppUpdateService.checkAndShowUpdateDialog(context);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = context.locale.languageCode;

    if (_homeCompanyCubit == null) {
      _homeCompanyCubit = sl<CompanyCubit>()..getCompany(languageCode: code);
    } else if (_languageCode != code) {
      // Language changed -> refetch company data in the new language.
      _homeCompanyCubit!.getCompany(languageCode: code);
    }
    _languageCode = code;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _homeCompanyCubit?.close();
    super.dispose();
  }

  Future<void> _toggleLanguage() async {
    final next = context.locale.languageCode == 'ar' ? 'en' : 'ar';
    await context.setLocale(Locale(next));
    if (mounted) setState(() {});
  }

  void _openAiChat() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AiChatBottomSheetWidget(),
    );
  }

  void _onTabChanged(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
    });
    _fadeController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    // New instances on every build so screens pick up the new locale,
    // while the cubits (and the element tree) stay the same.
    final pages = <Widget>[
      BlocProvider<CompanyCubit>.value(
        value: _homeCompanyCubit!,
        child: HomeScreen(
          embeddedInShell: true,
          onAiTap: _openAiChat,
          onToggleLanguage: _toggleLanguage,
        ),
      ),
      const DailyMovementScreen(),
      const PeriodicPreparationScreen(),
      const DailyInvoicesScreen(),
      ReportsScreen(onToggleLanguage: _toggleLanguage),
    ];

    // Light theme headers are light surfaces (dark status icons); dark theme
    // headers are dark surfaces (light status icons).
    final overlayStyle = Theme.of(context).brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: AppColor.erpBackground(context),
        body: Stack(
          children: [
            // ── Main Content with fade transition ──────────────────
            FadeTransition(
              opacity: _fadeAnimation,
              child: IndexedStack(index: _currentIndex, children: pages),
            ),
          ],
        ),
        bottomNavigationBar: BottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onTabChanged,
        ),
      ),
    );
  }
}
