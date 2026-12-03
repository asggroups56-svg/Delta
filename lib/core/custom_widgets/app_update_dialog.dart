import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/services/app_update_service.dart';
import 'package:my_template/core/theme/app_colors.dart';

class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog({super.key, required this.info});

  final AppUpdateInfo info;

  static Future<void> show(
    BuildContext context, {
    required AppUpdateInfo info,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AppUpdateDialog(info: info),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    String t(String ar, String en) => isAr ? ar : en;

    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);
    const primary = Color(0xFF2563EB);
    const emerald = Color(0xFF059669);

    return Dialog(
      backgroundColor: AppColor.cardColor(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Padding(
        padding: EdgeInsets.all(20.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 60.r,
                height: 60.r,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E40AF), Color(0xFF2563EB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18.r),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.system_update_rounded,
                  size: 30.r,
                  color: AppColor.whiteColor(context),
                ),
              ),
            ),
            Gap(14.h),
            Text(
              t('تحديث جديد متوفر', 'New Update Available'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: foreground,
                fontFamily: 'Tajawal',
              ),
            ),
            Gap(6.h),
            Text(
              t(
                'يتوفر إصدار أحدث من تطبيق Delta على المتجر. حدّث الآن للحصول على أحدث المميزات والتحسينات.',
                'A newer version of Delta is available on the Store. Update now to get the latest features and improvements.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5.sp,
                height: 1.45,
                color: muted,
                fontFamily: 'Tajawal',
              ),
            ),
            Gap(16.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColor.cardSurfaceColor(context),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColor.borderColor(context).withValues(alpha: 0.8),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          t('الإصدار الحالي', 'Current'),
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: muted,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                        Gap(3.h),
                        Text(
                          'v${info.currentVersion}',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: foreground,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isAr
                        ? Icons.arrow_back_rounded
                        : Icons.arrow_forward_rounded,
                    size: 18.r,
                    color: emerald,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          t('الإصدار الجديد', 'New Version'),
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: emerald,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                        Gap(3.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: emerald.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: emerald.withValues(alpha: 0.30),
                            ),
                          ),
                          child: Text(
                            'v${info.storeVersion}',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w800,
                              color: emerald,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (info.releaseNotes != null) ...[
              Gap(12.h),
              Container(
                constraints: BoxConstraints(maxHeight: 90.h),
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: primary.withValues(alpha: 0.14)),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    info.releaseNotes!,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      height: 1.4,
                      color: muted,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
              ),
            ],
            Gap(18.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: muted,
                      side: BorderSide(color: AppColor.borderColor(context)),
                      padding: EdgeInsets.symmetric(vertical: 11.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      t('لاحقاً', 'Later'),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ),
                Gap(10.w),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await AppUpdateService.openStoreUrl(info.storeUrl);
                    },
                    icon: Icon(Icons.open_in_new_rounded, size: 16.r),
                    label: Text(
                      t('تحديث الآن', 'Update Now'),
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: AppColor.whiteColor(context),
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 11.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
