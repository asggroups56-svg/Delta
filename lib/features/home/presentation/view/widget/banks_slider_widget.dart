import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/home/data/models/banks_data_model.dart';

class BanksSliderWidget extends StatefulWidget {
  final List<BANKSDATAModel>? banks;
  final ValueChanged<BANKSDATAModel>? onBankTap;

  const BanksSliderWidget({super.key, this.banks, this.onBankTap});

  @override
  State<BanksSliderWidget> createState() => _BanksSliderWidgetState();
}

class _BanksSliderWidgetState extends State<BanksSliderWidget> {
  late ScrollController _scrollController;
  Timer? _timer;
  late List<BANKSDATAModel> _bankList;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    // Only use the sample list when no list was supplied at all. An explicit
    // empty list means the endpoint returned no banks, so it must stay empty.
    _bankList = widget.banks ?? BANKSDATAModel.sampleBanks;

    _startScrolling();
  }

  @override
  void didUpdateWidget(covariant BanksSliderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.banks != oldWidget.banks && widget.banks != null) {
      setState(() {
        _bankList = widget.banks!;
      });
    }
  }

  void _startScrolling() {
    if (widget.onBankTap != null) return;
    _timer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      if (_scrollController.hasClients && _bankList.isNotEmpty) {
        final double maxScroll = _scrollController.position.maxScrollExtent;
        final double currentScroll = _scrollController.offset;

        if (currentScroll >= maxScroll) {
          _scrollController.jumpTo(0);
        } else {
          _scrollController.animateTo(
            currentScroll + 3,
            duration: const Duration(milliseconds: 60),
            curve: Curves.linear,
          );
        }
      }
    });
  }

  Color _getBankColor(int index) {
    const colors = [
      AppColor.emeraldTeal,
      AppColor.oceanBlue,
      AppColor.purpleAccent,
      AppColor.mintTeal,
      Color(0xFFE17055),
    ];
    return colors[index % colors.length];
  }

  String _getBankLogoText(BANKSDATAModel bank) {
    final name = bank.bankName ?? bank.bankNameEng ?? 'B';
    if (name.trim().isEmpty) return 'B';
    return name.trim().substring(0, 1).toUpperCase();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_bankList.isEmpty) {
      return const SizedBox.shrink();
    }

    final isArabic = context.locale.languageCode == 'ar';
    final interactive = widget.onBankTap != null;

    return SizedBox(
      height: 72.h,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: interactive
            ? const BouncingScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        itemCount: interactive ? _bankList.length : null,
        itemBuilder: (context, index) {
          final bank = _bankList[index % _bankList.length];
          final brandColor = _getBankColor(bank.bankCode ?? index);
          final displayName = isArabic
              ? (bank.bankName ?? bank.bankNameEng ?? '')
              : (bank.bankNameEng ?? bank.bankName ?? '');
          final logoText = _getBankLogoText(bank);

          return Padding(
            padding: EdgeInsetsDirectional.only(end: 8.w),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: interactive ? () => widget.onBankTap!(bank) : null,
                borderRadius: BorderRadius.circular(15.r),
                splashColor: brandColor.withValues(alpha: 0.08),
                highlightColor: brandColor.withValues(alpha: 0.04),
                child: Container(
                  constraints: BoxConstraints(minWidth: 154.w, maxWidth: 196.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 11.w,
                    vertical: 9.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.cardSurfaceColor(context),
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(
                      color: brandColor.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34.r,
                        height: 34.r,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              brandColor,
                              Color.lerp(brandColor, Colors.black, 0.18) ??
                                  brandColor,
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: brandColor.withValues(alpha: 0.28),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          logoText,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ),
                      Gap(9.w),
                      Flexible(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColor.titleFormFiledColor(context),
                                fontWeight: FontWeight.w800,
                                fontSize: 11.sp,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                            if (bank.bankAccNo != null) ...[
                              Gap(2.h),
                              Text(
                                '#${bank.bankAccNo!.toInt()}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.sp,
                                  color: AppColor.darkTextColor(context),
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Tajawal',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (interactive) ...[
                        Gap(6.w),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 11.r,
                          color: brandColor.withValues(alpha: 0.7),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
