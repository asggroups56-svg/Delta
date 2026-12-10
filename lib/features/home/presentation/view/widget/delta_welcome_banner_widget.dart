import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/services/services_locator.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_cubit.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_state.dart';

class DeltaWelcomeBannerWidget extends StatelessWidget {
  const DeltaWelcomeBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      context.read<CompanyCubit>();
      return const _DeltaWelcomeBannerContent();
    } catch (_) {
      return BlocProvider<CompanyCubit>(
        create: (ctx) => sl<CompanyCubit>()
          ..getCompany(languageCode: ctx.locale.languageCode),
        child: const _DeltaWelcomeBannerContent(),
      );
    }
  }
}

class _DeltaWelcomeBannerContent extends StatelessWidget {
  const _DeltaWelcomeBannerContent();

  static const Color _ink = Color(0xFF0B1730);
  static const Color _online = Color(0xFF34D399);

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final now = DateTime.now();
    final lang = isArabic ? 'ar' : 'en';

    final weekday = DateFormat('EEEE', lang).format(now);
    final dateText = DateFormat('d MMM yyyy', lang).format(now);

    final rawDb = CacheHelper.sharedPreferences.getString(
      CacheHelper.connectionNameKey,
    );

    return BlocBuilder<CompanyCubit, CompanyState>(
      builder: (context, state) {
        final company = state.status.isSuccess
            ? state.status.data?.first
            : null;

        final dbName = (rawDb != null && rawDb.trim().isNotEmpty)
            ? rawDb.trim()
            : (company?.companyName ?? 'Delta_DB');

        final journalConfig = company?.deltaconfig ?? '1';
        final isJrlUpdated = company?.jrlUpdate == 1;
        final journalValue = isJrlUpdated
            ? '$journalConfig (${isArabic ? 'محدثة' : 'Active'})'
            : '$journalConfig';

        final welcomeTitle = company != null
            ? (isArabic
                  ? (company.companyName ?? 'نظام دلتا ASG')
                  : (company.companyEname ??
                        company.companyName ??
                        'Delta ASG'))
            : (isArabic ? 'نظام دلتا ASG' : 'Delta ASG System');

        final muted = Colors.white.withValues(alpha: 0.6);

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: _ink,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            boxShadow: [
              BoxShadow(
                color: _ink.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: Stack(
              children: [
                // شبكة نقاط خفيفة تتلاشى باتجاه الزاوية
                Positioned.fill(
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (rect) => const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [Colors.white, Colors.transparent],
                      stops: [0.0, 0.75],
                    ).createShader(rect),
                    child: CustomPaint(painter: _DotGridPainter()),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.all(20.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // حالة النظام
                      Row(
                        children: [
                          Container(
                            width: 8.r,
                            height: 8.r,
                            decoration: const BoxDecoration(
                              color: _online,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Gap(7.w),
                          Text(
                            isArabic ? 'النظام متصل' : 'System online',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: _online,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            isArabic ? 'لوحة التحكم' : 'Dashboard',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: muted,
                            ),
                          ),
                        ],
                      ),

                      Gap(22.h),

                      Text(
                        isArabic ? 'مرحبًا بك في' : 'Welcome to',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: muted,
                        ),
                      ),
                      Gap(4.h),
                      Text(
                        welcomeTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.2,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Gap(8.h),
                      Text(
                        isArabic
                            ? 'الحسابات والحركات اليومية ومراكز التكلفة في مكان واحد.'
                            : 'Accounts, daily transactions and cost centers in one place.',
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: muted,
                          height: 1.5,
                        ),
                      ),

                      Gap(20.h),
                      Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                      Gap(14.h),

                      // شريط البيانات: التاريخ | اليومية | قاعدة البيانات
                      Row(
                        children: [
                          _statCell(label: weekday, value: dateText),
                          _divider(),
                          _statCell(
                            label: isArabic ? 'اليومية' : 'Journal',
                            value: journalValue,
                          ),
                          _divider(),
                          _statCell(
                            label: isArabic ? 'قاعدة البيانات' : 'Database',
                            value: dbName,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statCell({required String label, required String value}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5.sp,
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
          Gap(3.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 30.h,
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      color: Colors.white.withValues(alpha: 0.12),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.09);
    const gap = 16.0;
    for (double x = gap / 2; x < size.width; x += gap) {
      for (double y = gap / 2; y < size.height; y += gap) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}