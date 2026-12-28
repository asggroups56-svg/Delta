import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/images/app_images.dart';
import 'package:my_template/core/auth/session_manager.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/navigator_methods.dart';
import 'package:my_template/features/splash/presentation/view/widget/bottom_progress_indicator_footer_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
    _navigateToNext();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _navigateToNext() {
    final restoreFuture = _resolveNextRoute();

    Future.delayed(const Duration(milliseconds: 3200)).then((_) async {
      final nextRoute = await restoreFuture;
      if (!mounted) return;
      NavigatorMethods.pushReplacementNamed(context, nextRoute);
    });
  }

  /// Restores the stored session while the splash animation plays.
  ///
  /// The login screen is only shown when the user has no valid session and
  /// has already seen the onboarding; a first-ever launch starts onboarding.
  Future<String> _resolveNextRoute() async {
    try {
      final sessionManager = sl<SessionManager>();
      final onboardingSeen =
          CacheHelper.sharedPreferences.getBool(
            CacheHelper.onboardingSeenKey,
          ) ??
          false;

      if (!sessionManager.hasStoredSession) {
        return onboardingSeen
            ? RoutesName.loginScreen
            : RoutesName.onboardingScreen;
      }

      final status = await sessionManager.restoreSession();
      switch (status) {
        case SessionRestoreStatus.restored:
          return RoutesName.mainShellScreen;
        case SessionRestoreStatus.noSession:
          return onboardingSeen
              ? RoutesName.loginScreen
              : RoutesName.onboardingScreen;
        case SessionRestoreStatus.expired:
          return RoutesName.loginScreen;
        case SessionRestoreStatus.offline:
          // The session is still stored; let the user in and refresh once the
          // connection is back instead of showing the login screen again.
          return RoutesName.mainShellScreen;
      }
    } catch (_) {
      return RoutesName.loginScreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColor.darkBackground
        : AppColor.scaffoldColor(context);
    final surface = isDark ? AppColor.darkSurface : Colors.white;
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final primary = isDark ? AppColor.darkPrimary : AppColor.primaryColor(context);
    final muted = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Soft ambient radial glow behind the center logo
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, _) {
                  final t = _pulseAnimation.value;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.65 + (t * 0.14),
                        colors: [
                          primary.withValues(alpha: isDark ? 0.16 + (t * 0.06) : 0.12),
                          primary.withValues(alpha: isDark ? 0.04 : 0.03),
                          bgColor.withValues(alpha: 0),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Central Logo + Soft Halo + Wordmark
          Positioned.fill(
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 28.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ZoomIn(
                        duration: const Duration(milliseconds: 800),
                        child: AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            final t = _pulseAnimation.value;
                            return SizedBox(
                              width: 170.r,
                              height: 170.r,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Outer breathing halo ring
                                  Container(
                                    width: 152.r + (t * 16.r),
                                    height: 152.r + (t * 16.r),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: primary.withValues(
                                          alpha: (isDark ? 0.14 : 0.18) *
                                              (1 - t * 0.45),
                                        ),
                                        width: 1.2,
                                      ),
                                    ),
                                  ),
                                  // Middle luminous halo
                                  Container(
                                    width: 122.r + (t * 8.r),
                                    height: 122.r + (t * 8.r),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: primary.withValues(
                                        alpha: isDark
                                            ? 0.07 + (t * 0.04)
                                            : 0.06,
                                      ),
                                    ),
                                  ),
                                  child!,
                                ],
                              ),
                            );
                          },
                          child: Container(
                            width: 96.r,
                            height: 96.r,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: primary.withValues(
                                  alpha: isDark ? 0.45 : 0.3,
                                ),
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: primary.withValues(
                                    alpha: isDark ? 0.32 : 0.18,
                                  ),
                                  blurRadius: 34,
                                  spreadRadius: 2,
                                ),
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isDark ? 0.45 : 0.08,
                                  ),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              AppImages.assetsGlobalIconLogoAnimated,
                              width: 54.r,
                              height: 54.r,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  Image.asset(
                                    AppImages.assetsGlobalIconLogo,
                                    width: 46.r,
                                    height: 46.r,
                                    fit: BoxFit.contain,
                                  ),
                            ),
                          ),
                        ),
                      ),
                      Gap(24.h),
                      // Brand Wordmark
                      FadeInUp(
                        duration: const Duration(milliseconds: 600),
                        delay: const Duration(milliseconds: 220),
                        child: Text(
                          'DELTA ERP',
                          textAlign: TextAlign.center,
                          style: AppTextStyle.bodyMedium(context).copyWith(
                            fontSize: 30.sp,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4.0,
                            color: titleColor,
                          ),
                        ),
                      ),
                      Gap(8.h),
                      // Subtle Subtitle
                      FadeInUp(
                        duration: const Duration(milliseconds: 600),
                        delay: const Duration(milliseconds: 380),
                        child: Text(
                          AppLocaleKey.integratedBusinessManagementSystem.tr(),
                          textAlign: TextAlign.center,
                          style: AppTextStyle.bodySmall(context).copyWith(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w500,
                            color: muted,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      Gap(20.h),
                      // Slim glowing divider accent
                      FadeIn(
                        duration: const Duration(milliseconds: 700),
                        delay: const Duration(milliseconds: 520),
                        child: Container(
                          width: 40.w,
                          height: 2.5.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4.r),
                            gradient: LinearGradient(
                              colors: [
                                primary.withValues(alpha: 0.0),
                                primary,
                                primary.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Slim Bottom Progress Bar & Version
          const BottomProgressIndicatorFooterWidget(),
        ],
      ),
    );
  }
}
