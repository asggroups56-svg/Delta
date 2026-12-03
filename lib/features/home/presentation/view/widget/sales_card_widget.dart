import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

import 'accounting_ui.dart';
import 'new_entry_bottom_sheet_widget.dart';

class SalesCardWidget extends StatefulWidget {
  const SalesCardWidget({super.key});

  @override
  State<SalesCardWidget> createState() => _SalesCardWidgetState();
}

class _SalesCardWidgetState extends State<SalesCardWidget> {
  static const _accent = Color(0xFF7C3AED);

  int _currentPeriodIndex = 0;
  int _selectedBarIndex = 0;

  List<Map<String, dynamic>> _periods(bool isArabic) {
    if (isArabic) {
      return [
        {
          'title': 'أغسطس - سبتمبر 2026',
          'bars': [
            {
              'label': 'مستحق',
              'axis': 'مستحق',
              'height': 0.85,
              'amount': '45,200 ر.س',
            },
            {
              'label': '10 - 16 أغسطس',
              'axis': '10–16 أغس',
              'height': 0.45,
              'amount': '18,400 ر.س',
            },
            {
              'label': 'هذا الأسبوع',
              'axis': 'هذا الأسبوع',
              'height': 0.30,
              'amount': '12,100 ر.س',
            },
            {
              'label': '24 - 30 أغسطس',
              'axis': '24–30 أغس',
              'height': 0.70,
              'amount': '32,500 ر.س',
            },
            {
              'label': '31 أغسطس - 6 سبتمبر',
              'axis': '31–6 سبت',
              'height': 0.20,
              'amount': '8,600 ر.س',
            },
            {
              'label': 'غير مستحق',
              'axis': 'غير مستحق',
              'height': 0.35,
              'amount': '15,000 ر.س',
            },
          ],
        },
        {
          'title': 'يوليو - أغسطس 2026',
          'bars': [
            {
              'label': 'مستحق',
              'axis': 'مستحق',
              'height': 0.60,
              'amount': '28,000 ر.س',
            },
            {
              'label': '1 - 7 يوليو',
              'axis': '1–7 يوليو',
              'height': 0.50,
              'amount': '21,300 ر.س',
            },
            {
              'label': '8 - 14 يوليو',
              'axis': '8–14 يوليو',
              'height': 0.75,
              'amount': '39,000 ر.س',
            },
            {
              'label': '15 - 21 يوليو',
              'axis': '15–21 يوليو',
              'height': 0.40,
              'amount': '16,800 ر.س',
            },
            {
              'label': '22 - 31 يوليو',
              'axis': '22–31 يوليو',
              'height': 0.55,
              'amount': '24,200 ر.س',
            },
            {
              'label': 'غير مستحق',
              'axis': 'غير مستحق',
              'height': 0.25,
              'amount': '9,500 ر.س',
            },
          ],
        },
      ];
    }

    return [
      {
        'title': 'Aug – Sep 2026',
        'bars': [
          {
            'label': 'Due',
            'axis': 'Due',
            'height': 0.85,
            'amount': '45,200 SAR',
          },
          {
            'label': '10 - 16 Aug',
            'axis': '10–16 Aug',
            'height': 0.45,
            'amount': '18,400 SAR',
          },
          {
            'label': 'This week',
            'axis': 'This week',
            'height': 0.30,
            'amount': '12,100 SAR',
          },
          {
            'label': '24 - 30 Aug',
            'axis': '24–30 Aug',
            'height': 0.70,
            'amount': '32,500 SAR',
          },
          {
            'label': '31 Aug - 6 Sep',
            'axis': '31–6 Sep',
            'height': 0.20,
            'amount': '8,600 SAR',
          },
          {
            'label': 'Not due',
            'axis': 'Not due',
            'height': 0.35,
            'amount': '15,000 SAR',
          },
        ],
      },
      {
        'title': 'Jul – Aug 2026',
        'bars': [
          {
            'label': 'Due',
            'axis': 'Due',
            'height': 0.60,
            'amount': '28,000 SAR',
          },
          {
            'label': '1 - 7 Jul',
            'axis': '1–7 Jul',
            'height': 0.50,
            'amount': '21,300 SAR',
          },
          {
            'label': '8 - 14 Jul',
            'axis': '8–14 Jul',
            'height': 0.75,
            'amount': '39,000 SAR',
          },
          {
            'label': '15 - 21 Jul',
            'axis': '15–21 Jul',
            'height': 0.40,
            'amount': '16,800 SAR',
          },
          {
            'label': '22 - 31 Jul',
            'axis': '22–31 Jul',
            'height': 0.55,
            'amount': '24,200 SAR',
          },
          {
            'label': 'Not due',
            'axis': 'Not due',
            'height': 0.25,
            'amount': '9,500 SAR',
          },
        ],
      },
    ];
  }

  void _changePeriod(int delta) {
    setState(() {
      _currentPeriodIndex = (_currentPeriodIndex + delta + 2) % 2;
      _selectedBarIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final chartPeriods = _periods(isArabic);
    final currentPeriod = chartPeriods[_currentPeriodIndex];
    final List<Map<String, dynamic>> barData =
        currentPeriod['bars'] as List<Map<String, dynamic>>;
    final selected = barData[_selectedBarIndex];

    return FadeInUp(
      duration: const Duration(milliseconds: 350),
      child: AccountingCardShell(
        accent: _accent,
        icon: Icons.show_chart_rounded,
        title: AppLocaleKey.salesCard.tr(),
        subtitle: AppLocaleKey.salesDesc.tr(),
        trailing: _periodSelector(context, currentPeriod['title'] as String),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _selectedSummary(context, selected),
            Gap(16.h),
            _buildChart(context, barData),
            Gap(14.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    isArabic
                        ? 'اضغط على أي عمود لعرض قيمته'
                        : 'Tap a bar to inspect its value',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColor.darkTextColor(context),
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
                Gap(10.w),
                AccountingGradientButton(
                  label: AppLocaleKey.newBtn.tr(),
                  accent: _accent,
                  icon: Icons.add_rounded,
                  onTap: () => NewEntryBottomSheetWidget.show(
                    context,
                    AppLocaleKey.salesCard.tr(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _periodSelector(BuildContext context, String title) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: _accent.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _periodArrow(Icons.chevron_left_rounded, () => _changePeriod(-1)),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 112.w),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w700,
                  color: _accent,
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
          ),
          _periodArrow(Icons.chevron_right_rounded, () => _changePeriod(1)),
        ],
      ),
    );
  }

  Widget _periodArrow(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7.r),
      child: Padding(
        padding: EdgeInsets.all(3.r),
        child: Icon(icon, size: 16.r, color: _accent),
      ),
    );
  }

  Widget _selectedSummary(BuildContext context, Map<String, dynamic> selected) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _accent.withValues(alpha: 0.10),
            _accent.withValues(alpha: 0.03),
          ],
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
        ),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: _accent.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Container(
            width: 8.r,
            height: 8.r,
            decoration: BoxDecoration(
              color: _accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _accent.withValues(alpha: 0.45),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          Gap(8.w),
          Expanded(
            child: Text(
              selected['label'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: AppColor.titleFormFiledColor(context),
                fontFamily: 'Tajawal',
              ),
            ),
          ),
          Gap(8.w),
          Text(
            selected['amount'] as String,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w900,
              color: _accent,
              fontFamily: 'Tajawal',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(BuildContext context, List<Map<String, dynamic>> barData) {
    final muted = AppColor.darkTextColor(context);
    final border = AppColor.borderColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 168.h,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(bottom: 38.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  3,
                  (_) => Container(
                    height: 1,
                    color: border.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(barData.length, (index) {
              final data = barData[index];
              final heightFactor = data['height'] as double;
              final label = (data['axis'] ?? data['label']) as String;
              final isSelected = _selectedBarIndex == index;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedBarIndex = index),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          width: double.infinity,
                          height: 104.h * heightFactor,
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [
                                      _accent,
                                      _accent.withValues(alpha: 0.45),
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  )
                                : null,
                            color: isSelected
                                ? null
                                : _accent.withValues(
                                    alpha: isDark ? 0.24 : 0.13,
                                  ),
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(6.r),
                              bottom: Radius.circular(4.r),
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? _accent.withValues(alpha: 0.75)
                                  : _accent.withValues(
                                      alpha: isDark ? 0.20 : 0.10,
                                    ),
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: _accent.withValues(alpha: 0.25),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        Gap(8.h),
                        SizedBox(
                          height: 30.h,
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 8.sp,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: isSelected ? _accent : muted,
                              fontFamily: 'Tajawal',
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
