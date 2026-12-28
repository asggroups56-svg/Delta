// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Colors shared by the two access screens. The dark values match the
/// reference screens; the light values keep the same hierarchy in light mode.
class AuthColors {
  const AuthColors._();

  static bool dark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color background(BuildContext context) =>
      dark(context) ? const Color(0xFF090D16) : const Color(0xFFF1F5F9);

  static Color header(BuildContext context) =>
      dark(context) ? const Color(0xFF111827) : Colors.white;

  static Color surface(BuildContext context) =>
      dark(context) ? const Color(0xFF111827) : Colors.white;

  static Color surfaceAlt(BuildContext context) =>
      dark(context) ? const Color(0xFF1A2333) : const Color(0xFFF8FAFC);

  static Color field(BuildContext context) =>
      dark(context) ? const Color(0xFF090D16) : Colors.white;

  static Color border(BuildContext context) =>
      dark(context) ? const Color(0xFF1F2937) : const Color(0xFFCBD5E1);

  static Color strongBorder(BuildContext context) =>
      dark(context) ? const Color(0xFF12658A) : const Color(0xFF0284C7);

  static Color text(BuildContext context) =>
      dark(context) ? const Color(0xFFE8EEF7) : const Color(0xFF0F172A);

  static Color muted(BuildContext context) =>
      dark(context) ? const Color(0xFF8B99AD) : const Color(0xFF64748B);

  static Color hint(BuildContext context) =>
      dark(context) ? const Color(0xFF8795A9) : const Color(0xFF64748B);

  static Color accent(BuildContext context) =>
      dark(context) ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);

  static Color button(BuildContext context) =>
      dark(context) ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF);

  static Color buttonText(BuildContext context) =>
      dark(context) ? const Color(0xFF07111E) : Colors.white;

  static Color brandBorder(BuildContext context) =>
      dark(context) ? const Color(0xFF14547D) : const Color(0xFFBAE6FD);

  static Color success(BuildContext context) =>
      dark(context) ? const Color(0xFF16C79A) : const Color(0xFF0E8A6B);

  static Color successBorder(BuildContext context) =>
      dark(context) ? const Color(0xFF157A72) : const Color(0xFF99D9C8);

  static Color warning(BuildContext context) =>
      dark(context) ? const Color(0xFFE6B42E) : const Color(0xFF9A6700);

  static Color warningBorder(BuildContext context) =>
      dark(context) ? const Color(0xFF84651B) : const Color(0xFFD9B15E);

  static Color danger(BuildContext context) =>
      dark(context) ? const Color(0xFFF6A6B5) : const Color(0xFFB42318);

  static Color dangerSurface(BuildContext context) =>
      dark(context) ? const Color(0xFF3A1B24) : const Color(0xFFFEF2F2);

  static Color dangerBorder(BuildContext context) =>
      dark(context) ? const Color(0xFF9A3D51) : const Color(0xFFFCA5A5);
}
