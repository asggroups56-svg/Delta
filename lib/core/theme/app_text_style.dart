// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';
import 'app_font.dart';

class AppTextStyle {
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Generic factory method to create custom text styles - reduces code duplication
  static TextStyle _buildStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double? letterSpacing,
    double? height,
    List<FontFeature>? fontFeatures,
    TextDecoration decoration = TextDecoration.none,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: fontFeatures,
      decoration: decoration,
      fontFamily: AppFont.family,
    );
  }

  // ─── Size & Weight Presets ───
  static const FontWeight _regular = FontWeight.w400;
  static const FontWeight _medium = FontWeight.w500;
  static const FontWeight _semibold = FontWeight.w600;
  static const FontWeight _bold = FontWeight.w700;

  // ─── Semantic text styles ───
  static TextStyle appBarStyle(BuildContext context, {bool listen = true}) {
    return _buildStyle(
      fontSize: 18.sp,
      fontWeight: _bold,
      color: AppColor.appBarTextColor(context, listen: listen),
    );
  }

  static TextStyle buttonStyle(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 16.sp,
      fontWeight: _medium,
      color: color ?? AppColor.buttonTextColor(context, listen: listen),
    );
  }

  // ─── Dark text styles (size: 16, 12, 10 with weight 600) ───
  static TextStyle text16SDark(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 16.sp,
      fontWeight: _semibold,
      color: color ?? AppColor.darkTextColor(context, listen: listen),
    );
  }

  static TextStyle text12SDark(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 12.sp,
      fontWeight: _semibold,
      color: color ?? AppColor.darkTextColor(context, listen: listen),
    );
  }

  static TextStyle text10SDark(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 10.sp,
      fontWeight: _semibold,
      color: color ?? AppColor.darkTextColor(context, listen: listen),
    );
  }

  // ─── Primary color text styles ───
  static TextStyle text14MPrimary(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 14.sp,
      fontWeight: _medium,
      color: color ?? AppColor.primaryColor(context, listen: listen),
    );
  }

  // ─── Secondary color text styles ───
  static TextStyle text16MSecond(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 16.sp,
      fontWeight: _medium,
      color: color ?? AppColor.secondAppColor(context, listen: listen),
    );
  }

  // ─── Grey text styles ───
  static TextStyle text14RGrey(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 14.sp,
      fontWeight: _medium,
      color: color ?? AppColor.greyColor(context, listen: listen),
    );
  }

  static TextStyle textFormStyle(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 14.sp,
      fontWeight: _medium,
      color: color ?? AppColor.textFormColor(context, listen: listen),
    );
  }

  static TextStyle formTitleStyle(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 13.sp,
      fontWeight: _semibold,
      color: color ?? AppColor.titleFormFiledColor(context, listen: listen),
    );
  }

  static TextStyle mainAppColor(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 16.sp,
      fontWeight: _medium,
      color: color ?? AppColor.primaryColor(context, listen: listen),
    );
  }

  static TextStyle hintStyle(
    BuildContext context, {
    bool listen = true,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: 16.sp,
      fontWeight: _medium,
      color: color ?? AppColor.greyColor(context, listen: listen),
    );
  }

  // ─── Reusable Standard Styles ───────────────────────────────────────────
  static TextStyle titleBold(
    BuildContext context, {
    double fontSize = 18,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: fontSize.sp,
      fontWeight: _bold,
      color: color ?? AppColor.titleFormFiledColor(context),
    );
  }

  static TextStyle bodyMedium(
    BuildContext context, {
    double fontSize = 13,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: fontSize.sp,
      fontWeight: _regular,
      color: color ?? AppColor.darkTextColor(context),
    );
  }

  static TextStyle bodySmall(
    BuildContext context, {
    double fontSize = 11,
    Color? color,
  }) {
    return _buildStyle(
      fontSize: fontSize.sp,
      fontWeight: _regular,
      color: color ?? AppColor.greyColor(context),
    );
  }

  // ─── Additional common text styles for better code reuse ───

  /// Large heading style
  static TextStyle heading1(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 28.sp,
      fontWeight: _bold,
      color: color ?? AppColor.darkTextColor(context),
    );
  }

  /// Medium heading style
  static TextStyle heading2(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 24.sp,
      fontWeight: _bold,
      color: color ?? AppColor.darkTextColor(context),
    );
  }

  /// Small heading style
  static TextStyle heading3(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 20.sp,
      fontWeight: _semibold,
      color: color ?? AppColor.darkTextColor(context),
    );
  }

  /// Body large text
  static TextStyle bodyLarge(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 16.sp,
      fontWeight: _regular,
      color: color ?? AppColor.darkTextColor(context),
    );
  }

  /// Body extra small text
  static TextStyle bodyExtraSmall(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 10.sp,
      fontWeight: _regular,
      color: color ?? AppColor.greyColor(context),
    );
  }

  /// Caption text (extra small)
  static TextStyle caption(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 11.sp,
      fontWeight: _regular,
      color: color ?? AppColor.greyColor(context),
    );
  }

  /// Label text
  static TextStyle label(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 12.sp,
      fontWeight: _semibold,
      color: color ?? AppColor.darkTextColor(context),
    );
  }

  // ─── ERP adaptive typography ───────────────────────────────────────────────

  /// Builds an IBM Plex Sans Arabic text style for the ERP screens. Defaults to the primary
  /// ERP text color (resolved for the active light/dark theme) so callers only
  /// pass what differs.
  static TextStyle erp({
    required BuildContext context,
    double size = 13,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
    bool tabularNumbers = false,
  }) {
    return TextStyle(
      fontSize: size.sp,
      fontWeight: weight,
      color: color ?? AppColor.erpTextPrimary(context),
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabularNumbers ? tabularFigures : null,
      fontFamily: AppFont.family,
    );
  }

  static TextStyle pageTitle(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 18.sp,
      fontWeight: _bold,
      color: color ?? AppColor.erpTextPrimary(context),
    );
  }

  static TextStyle sectionTitle(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 16.sp,
      fontWeight: _bold,
      color: color ?? AppColor.erpTextPrimary(context),
    );
  }

  static TextStyle cardTitle(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 14.sp,
      fontWeight: _semibold,
      color: color ?? AppColor.erpTextPrimary(context),
    );
  }

  static TextStyle body(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 13.sp,
      fontWeight: _regular,
      color: color ?? AppColor.erpTextPrimary(context),
    );
  }

  static TextStyle bigNumber(BuildContext context, {Color? color}) {
    return _buildStyle(
      fontSize: 18.sp,
      fontWeight: _bold,
      color: color ?? AppColor.erpTextPrimary(context),
      fontFeatures: tabularFigures,
    );
  }
}
