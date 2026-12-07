import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_cubit.dart';
import 'package:my_template/features/company/presentation/view/cubit/company_state.dart';

/// The landing header: a personal greeting, the active workspace, quick
/// utilities and a single command bar that opens Delta AI.
class HomeDashboardHeaderWidget extends StatelessWidget {
  const HomeDashboardHeaderWidget({
    super.key,
    required this.onToggleLanguage,
    required this.onAiTap,
    this.onOpenDrawer,
  });

  final VoidCallback onToggleLanguage;
  final VoidCallback onAiTap;
  final VoidCallback? onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final now = DateTime.now();
    final dateText = DateFormat(
      isArabic ? 'EEEE، d MMM' : 'EEE, d MMM',
      isArabic ? 'ar' : 'en',
    ).format(now);
    final primary = AppColor.primaryColor(context);

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 10.h, 16.w, 12.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            primary.withValues(alpha: 0.11),
            primary.withValues(alpha: 0.03),
            primary.withValues(alpha: 0),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _WorkspaceAvatar(onTap: onOpenDrawer),
              Gap(10.w),
              Expanded(
                child: BlocBuilder<CompanyCubit, CompanyState>(
                  builder: (context, state) {
                    final company = state.status.isSuccess
                        ? state.status.data?.first
                        : null;
                    final companyName = isArabic
                        ? (company?.companyName ?? 'دلتا ASG')
                        : (company?.companyEname ??
                              company?.companyName ??
                              'Delta ASG');

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(isArabic, now.hour),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18.5.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColor.titleFormFiledColor(context),
                            letterSpacing: -0.4,
                            height: 1.15,
                          ),
                        ),
                        Gap(3.h),
                        Row(
                          children: [
                            Container(
                              width: 5.r,
                              height: 5.r,
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Gap(5.w),
                            Expanded(
                              child: Text(
                                '$companyName · $dateText',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.8.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.darkTextColor(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
              Gap(6.w),
              _HeaderIconButton(
                icon: Icons.notifications_none_rounded,
                showDot: true,
                onTap: () => _showNotifications(context, isArabic),
              ),
              Gap(6.w),
              _LanguageChip(
                label: AppLocaleKey.langSwitchShort.tr(),
                onTap: onToggleLanguage,
              ),
            ],
          ),
          Gap(12.h),
          _AiCommandBar(isArabic: isArabic, onTap: onAiTap),
        ],
      ),
    );
  }

  String _greeting(bool isArabic, int hour) {
    if (hour < 12) {
      return isArabic ? 'صباح الخير' : 'Good morning';
    }
    if (hour < 17) {
      return isArabic ? 'مساء الخير' : 'Good afternoon';
    }
    return isArabic ? 'مساء الخير' : 'Good evening';
  }

  void _showNotifications(BuildContext context, bool isArabic) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _NotificationsSheet(isArabic: isArabic),
    );
  }
}

class _WorkspaceAvatar extends StatelessWidget {
  const _WorkspaceAvatar({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 43.r,
          height: 43.r,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E40AF), Color(0xFF2563EB)],
            ),
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E40AF).withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(Icons.insights_rounded, size: 22.r, color: Colors.white),
        ),
        Positioned(
          bottom: -1.r,
          right: -1.r,
          child: Container(
            width: 11.r,
            height: 11.r,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColor.scaffoldColor(context),
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );

    if (onTap == null) return avatar;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: avatar,
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: AppColor.cardColor(context),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColor.borderColor(context)),
              ),
              child: Icon(
                icon,
                size: 18.r,
                color: AppColor.darkTextColor(context),
              ),
            ),
            if (showDot)
              Positioned(
                top: 6.r,
                right: 7.r,
                child: Container(
                  width: 7.r,
                  height: 7.r,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColor.cardColor(context),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          height: 36.r,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColor.primaryColor(context).withValues(alpha: 0.10),
                AppColor.cardColor(context),
              ],
            ),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColor.primaryColor(context).withValues(alpha: 0.20),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.translate_rounded,
                size: 14.r,
                color: AppColor.primaryColor(context),
              ),
              Gap(5.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.8.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColor.primaryColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiCommandBar extends StatelessWidget {
  const _AiCommandBar({required this.isArabic, required this.onTap});

  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [
                AppColor.primaryColor(context).withValues(alpha: 0.08),
                AppColor.cardColor(context),
              ],
            ),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: AppColor.primaryColor(context).withValues(alpha: 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(
                  0xFF0F172A,
                ).withValues(alpha: isDark ? 0.22 : 0.045),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 28.r,
                height: 28.r,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                  ),
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 15.r,
                  color: Colors.white,
                ),
              ),
              Gap(9.w),
              Expanded(
                child: Text(
                  isArabic
                      ? 'اسأل دلتا AI أو ابحث عن أي شيء...'
                      : 'Ask Delta AI or search anything...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColor.darkTextColor(context),
                  ),
                ),
              ),
              Gap(6.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(7.r),
                  border: Border.all(
                    color: const Color(0xFF7C3AED).withValues(alpha: 0.18),
                  ),
                ),
                child: Text(
                  'AI',
                  style: TextStyle(
                    fontSize: 8.5.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF7C3AED),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Gap(7.w),
              Icon(
                Icons.arrow_forward_rounded,
                size: 15.r,
                color: AppColor.primaryColor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        icon: Icons.cloud_done_rounded,
        color: const Color(0xFF059669),
        title: isArabic ? 'تمت مزامنة لوحة البيانات' : 'Dashboard synced',
        subtitle: isArabic
            ? 'بيانات مالية محدثة الآن'
            : 'Financial data refreshed just now',
      ),
      (
        icon: Icons.verified_user_rounded,
        color: const Color(0xFF2563EB),
        title: isArabic ? 'السنة المالية نشطة' : 'Fiscal year active',
        subtitle: isArabic
            ? 'الفترة المحاسبية الحالية مفتوحة'
            : 'The current accounting period is open',
      ),
      (
        icon: Icons.auto_awesome_rounded,
        color: const Color(0xFF7C3AED),
        title: isArabic ? 'مساعد دلتا جاهز' : 'Delta AI is ready',
        subtitle: isArabic
            ? 'اسأل عن أي رقم أو تقرير'
            : 'Ask about any number or report',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 18.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColor.borderColor(context),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              Gap(16.h),
              Row(
                children: [
                  Container(
                    width: 38.r,
                    height: 38.r,
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor(
                        context,
                      ).withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.notifications_active_outlined,
                      size: 19.r,
                      color: AppColor.primaryColor(context),
                    ),
                  ),
                  Gap(10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic ? 'الإشعارات' : 'Notifications',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColor.titleFormFiledColor(context),
                          ),
                        ),
                        Gap(1.h),
                        Text(
                          isArabic ? 'حالة مساحة العمل' : 'Workspace status',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: AppColor.darkTextColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Gap(14.h),
              for (var index = 0; index < items.length; index++) ...[
                if (index > 0) Gap(10.h),
                _NotificationTile(item: items[index]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final ({IconData icon, Color color, String title, String subtitle}) item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: AppColor.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColor.borderColor(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 30.r,
            height: 30.r,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9.r),
            ),
            child: Icon(item.icon, size: 15.r, color: item.color),
          ),
          Gap(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColor.titleFormFiledColor(context),
                  ),
                ),
                Gap(2.h),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    color: AppColor.darkTextColor(context),
                  ),
                ),
              ],
            ),
          ),
          Gap(8.w),
          Container(
            width: 7.r,
            height: 7.r,
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
