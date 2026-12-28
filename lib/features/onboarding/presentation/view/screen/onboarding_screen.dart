import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/images/app_images.dart';
import 'package:my_template/core/routes/routes_name.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/core/utils/navigator_methods.dart';
import 'package:my_template/features/onboarding/data/model/on_boarding_type.dart';
import 'package:my_template/features/onboarding/presentation/view/widget/page_slide_widget.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const Duration _storyDuration = Duration(seconds: 4);

  final PageController _pageController = PageController();
  late final AnimationController _storyController;
  int _currentIndex = 0;
  bool _isPaused = false;
  bool _isNavigating = false;

  static const List<OnboardingItemModel> _items = [
    OnboardingItemModel(
      titleKey: AppLocaleKey.onboardingTitle1,
      subtitleKey: AppLocaleKey.onboardingSubtitle1,
      accentColor: Color(0xFF38BDF8),
      type: OnboardingType.allInOne,
    ),
    OnboardingItemModel(
      titleKey: AppLocaleKey.onboardingTitle2,
      subtitleKey: AppLocaleKey.onboardingSubtitle2,
      accentColor: Color(0xFF34D399),
      type: OnboardingType.analytics,
    ),
    OnboardingItemModel(
      titleKey: AppLocaleKey.onboardingTitle3,
      subtitleKey: AppLocaleKey.onboardingSubtitle3,
      accentColor: Color(0xFFA78BFA),
      type: OnboardingType.automation,
    ),
  ];

  bool get _isArabic => context.locale.languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _storyController = AnimationController(
      vsync: this,
      duration: _storyDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          _onNext();
        }
      });
    _storyController.forward();
  }

  @override
  void dispose() {
    _storyController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _restartStory() {
    _storyController.reset();
    if (!_isPaused) {
      _storyController.forward();
    }
  }

  void _goToPage(int index) {
    final target = index.clamp(0, _items.length - 1);
    if (target == _currentIndex) {
      _restartStory();
      return;
    }
    _storyController.stop();
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
    setState(() => _currentIndex = target);
    _restartStory();
  }

  void _onNext() {
    if (_isNavigating) return;
    if (_currentIndex < _items.length - 1) {
      _goToPage(_currentIndex + 1);
    } else {
      _navigateToLogin();
    }
  }

  void _onPrevious() {
    if (_currentIndex > 0) {
      _goToPage(_currentIndex - 1);
    } else {
      _restartStory();
    }
  }

  void _pauseStory() {
    if (_isPaused) return;
    _isPaused = true;
    _storyController.stop();
  }

  void _resumeStory() {
    if (!_isPaused || _isNavigating) return;
    _isPaused = false;
    _storyController.forward();
  }

  void _handleTapUp(TapUpDetails details, double screenWidth) {
    final dx = details.localPosition.dx;
    final tappedLeft = dx < screenWidth * 0.35;
    final tappedRight = dx > screenWidth * 0.65;

    if (_isArabic) {
      // RTL: tap left -> next, tap right -> previous
      if (tappedLeft) {
        _onNext();
      } else if (tappedRight) {
        _onPrevious();
      }
    } else {
      // LTR: tap right -> next, tap left -> previous
      if (tappedRight) {
        _onNext();
      } else if (tappedLeft) {
        _onPrevious();
      }
    }
  }

  Future<void> _navigateToLogin() async {
    if (_isNavigating) return;
    _isNavigating = true;
    _storyController.stop();
    await CacheHelper().saveData(
      key: CacheHelper.onboardingSeenKey,
      value: true,
    );
    if (!mounted) return;
    NavigatorMethods.pushReplacementNamed(
      context,
      RoutesName.accountAccessScreen,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentItem = _items[_currentIndex];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColor.darkBackground
        : AppColor.scaffoldColor(context);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact =
                constraints.maxHeight < 560 &&
                constraints.maxWidth > constraints.maxHeight;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isCompact ? 900 : 520,
                ),
                child: Column(
                  children: [
                    _buildStoryProgressBars(
                      isDark
                          ? AppColor.darkSuccess
                          : const Color(0xFF059669),
                    ),
                    _buildTopBar(),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onLongPressStart: (_) => _pauseStory(),
                        onLongPressEnd: (_) => _resumeStory(),
                        onLongPressCancel: _resumeStory,
                        onTapUp: (details) =>
                            _handleTapUp(details, constraints.maxWidth),
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _items.length,
                          onPageChanged: (index) {
                            if (index == _currentIndex) return;
                            setState(() => _currentIndex = index);
                            _restartStory();
                          },
                          itemBuilder: (context, index) {
                            return PageSlideWidget(
                              item: _items[index],
                              isCompact: isCompact,
                            );
                          },
                        ),
                      ),
                    ),
                    _buildBottomBar(currentItem, isCompact: isCompact),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// WhatsApp / Stories-style segmented progress bars at the top of the screen.
  Widget _buildStoryProgressBars(Color activeColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.black.withValues(alpha: 0.12);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 2.h),
      child: AnimatedBuilder(
        animation: _storyController,
        builder: (context, _) {
          return Row(
            children: List.generate(_items.length, (index) {
              double fill;
              if (index < _currentIndex) {
                fill = 1.0;
              } else if (index == _currentIndex) {
                fill = _storyController.value;
              } else {
                fill = 0.0;
              }

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3.w),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: SizedBox(
                      height: 4.h,
                      child: LinearProgressIndicator(
                        value: fill.clamp(0.0, 1.0),
                        backgroundColor: trackColor,
                        valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                        minHeight: 4.h,
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildTopBar() {
    final isLastPage = _currentIndex == _items.length - 1;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark
        ? AppColor.darkPrimary
        : AppColor.primaryColor(context);
    final surface = isDark ? AppColor.darkSurface : AppColor.cardColor(context);
    final border = isDark ? AppColor.darkBorder : AppColor.borderColor(context);
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.titleFormFiledColor(context);
    final mutedColor = isDark
        ? AppColor.darkTextSecondary
        : AppColor.darkTextColor(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 4.h),
      child: Row(
        children: [
          // Brand mark
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColor.darkPrimaryContainer.withValues(alpha: 0.45)
                  : primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: primary.withValues(alpha: isDark ? 0.35 : 0.25),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(6.r),
              child: Image.asset(
                AppImages.assetsGlobalIconLogo,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Gap(11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocaleKey.appName.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.bodyMedium(context).copyWith(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: titleColor,
                  ),
                ),
                Gap(1.h),
                Text(
                  AppLocaleKey.appSubtitle.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.bodySmall(context).copyWith(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w600,
                    color: primary,
                  ),
                ),
              ],
            ),
          ),
          Gap(8.w),
          // Skip button hidden on the last page
          AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: isLastPage ? 0 : 1,
            child: IgnorePointer(
              ignoring: isLastPage,
              child: TextButton(
                onPressed: _navigateToLogin,
                style: TextButton.styleFrom(
                  backgroundColor: surface,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: StadiumBorder(
                    side: BorderSide(color: border),
                  ),
                ),
                child: Text(
                  AppLocaleKey.skip.tr(),
                  style: AppTextStyle.bodySmall(context).copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
    OnboardingItemModel currentItem, {
    required bool isCompact,
  }) {
    final isLastPage = _currentIndex == _items.length - 1;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ctaBg = isDark
        ? AppColor.darkPrimary
        : AppColor.primaryColor(context);
    final ctaFg = isDark ? AppColor.darkBackground : Colors.white;

    return Padding(
      padding: isCompact
          ? EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 10.h)
          : EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 18.h),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isCompact ? 440 : double.infinity,
          ),
          child: SizedBox(
            width: double.infinity,
            height: isCompact ? 48.h : 54.h,
            child: ElevatedButton(
              onPressed: _onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: ctaBg,
                foregroundColor: ctaFg,
                shadowColor: Colors.transparent,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLastPage) ...[
                    Icon(
                      Icons.rocket_launch_outlined,
                      size: 19.r,
                      color: ctaFg,
                    ),
                    Gap(8.w),
                  ],
                  Flexible(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Text(
                        isLastPage
                            ? AppLocaleKey.startNow.tr()
                            : AppLocaleKey.next.tr(),
                        key: ValueKey('cta_label_$isLastPage'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: ctaFg,
                        ),
                      ),
                    ),
                  ),
                  if (!isLastPage) ...[
                    Gap(8.w),
                    Icon(
                      _isArabic
                          ? Icons.arrow_back_rounded
                          : Icons.arrow_forward_rounded,
                      size: 19.r,
                      color: ctaFg,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
