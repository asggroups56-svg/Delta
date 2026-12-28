import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/cubit/app_theme_cubit.dart';
import 'package:my_template/core/theme/theme_enum.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

/// Animated Light/Dark appearance switch shared by the ERP headers.
class ErpThemeToggleButton extends StatelessWidget {
  const ErpThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppThemeCubit, AppThemeState>(
      builder: (context, state) {
        final isDark = context.read<AppThemeCubit>().theme == ThemeEnum.dark;
        final icon = isDark
            ? Icons.light_mode_rounded
            : Icons.dark_mode_rounded;
        final tooltip =
            (isDark ? AppLocaleKey.lightMode : AppLocaleKey.darkMode).tr();
        final accent = AppColor.erpPrimary(context);

        return Tooltip(
          message: tooltip,
          child: Material(
            color: AppColor.erpSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
              side: BorderSide(color: AppColor.erpBorder(context)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: context.read<AppThemeCubit>().toggleTheme,
              child: SizedBox(
                width: 40.r,
                height: 40.r,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 420),
                    switchInCurve: Curves.easeOutBack,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) {
                      return RotationTransition(
                        turns: Tween<double>(
                          begin: -0.2,
                          end: 0,
                        ).animate(animation),
                        child: ScaleTransition(scale: animation, child: child),
                      );
                    },
                    child: Icon(
                      icon,
                      key: ValueKey(isDark),
                      size: 19.r,
                      color: accent,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
