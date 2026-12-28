import 'package:flutter/material.dart';
import '../extension/context_extension.dart';
import 'app_colors.dart';
import 'app_font.dart';
import 'app_text_style.dart';
import 'app_theme.dart';

ThemeData appThemeData(BuildContext context) {
  final brightness = AppTheme.getByTheme(
    context,
    light: Brightness.light,
    dark: Brightness.dark,
  );
  final baseTheme = brightness == Brightness.dark
      ? ThemeData(brightness: Brightness.dark, fontFamily: AppFont.family)
      : ThemeData(brightness: Brightness.light, fontFamily: AppFont.family);
  final primaryTextColor = AppColor.titleFormFiledColor(context);
  final secondaryTextColor = AppColor.darkTextColor(context);
  return baseTheme.copyWith(
    primaryColor: AppColor.primaryColor(context),
    visualDensity: VisualDensity.adaptivePlatformDensity,
    useMaterial3: false,
    hintColor: AppColor.hintColor(context),
    brightness: brightness,
    textTheme: baseTheme.textTheme.apply(
      bodyColor: primaryTextColor,
      displayColor: primaryTextColor,
      fontFamily: context.fontFamily(),
    ),
    primaryTextTheme: baseTheme.primaryTextTheme.apply(
      bodyColor: primaryTextColor,
      displayColor: primaryTextColor,
      fontFamily: context.fontFamily(),
    ),
    iconTheme: IconThemeData(color: secondaryTextColor),
    dividerColor: AppColor.borderColor(context),
    buttonTheme: ButtonThemeData(
      buttonColor: AppColor.primaryColor(context),
      alignedDropdown: true,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: brightness == Brightness.dark
          ? AppColor.darkSurfaceVariant
          : AppColor.textFormFillColor(context),
      hintStyle: TextStyle(color: AppColor.hintColor(context)),
      labelStyle: TextStyle(color: secondaryTextColor),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: AppColor.borderColor(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(
          color: AppColor.primaryColor(context),
          width: 1.2,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: AppColor.borderColor(context)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: AppColor.primaryColor(context),
        foregroundColor: brightness == Brightness.dark
            ? AppColor.darkBackground
            : Colors.white,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColor.cardColor(context),
        foregroundColor: primaryTextColor,
        side: BorderSide(color: AppColor.borderColor(context)),
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColor.scaffoldColor(context),
      modalBackgroundColor: AppColor.scaffoldColor(context),
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      modalBarrierColor: Colors.black.withValues(alpha: 0.6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      dragHandleColor: secondaryTextColor.withValues(alpha: 0.35),
      dragHandleSize: const Size(40, 4),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColor.cardColor(context),
      surfaceTintColor: Colors.transparent,
    ),
    colorScheme: ColorScheme.fromSwatch().copyWith(
      primary: AppColor.primaryColor(context),
      secondary: AppColor.secondAppColor(context),
      surface: AppColor.cardColor(context),
      onSurface: primaryTextColor,
      onPrimary: AppColor.buttonTextColor(context),
      error: AppColor.erpRed(context),
      onError: AppColor.buttonTextColor(context),
      outline: AppColor.borderColor(context),
      brightness: brightness,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColor.appBarColor(context),
      elevation: 0,
      centerTitle: true,
      titleTextStyle: AppTextStyle.appBarStyle(context),
      foregroundColor: AppColor.appBarTextColor(context),
    ),
    scaffoldBackgroundColor: AppColor.scaffoldColor(context),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColor.primaryColor(context),
      selectionColor: AppColor.primaryColor(context).withValues(alpha: 0.25),
      selectionHandleColor: AppColor.primaryColor(context),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColor.cardColor(context),
      textStyle: TextStyle(color: primaryTextColor),
    ),
    listTileTheme: ListTileThemeData(
      textColor: primaryTextColor,
      iconColor: secondaryTextColor,
    ),
    platform: TargetPlatform.iOS,
  );
}

List<BoxShadow> appShadow = [
  const BoxShadow(
    color: Color(0x3FD3D1D8),
    blurRadius: 22.5,
    offset: Offset(11.25, 11.25),
    spreadRadius: 0,
  ),
];
