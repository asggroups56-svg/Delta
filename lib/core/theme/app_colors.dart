// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_theme.dart';

class AppColor {
  // ── Dark Palette Tokens (matching screenshots) ───────────────────────────
  static const Color darkPaletteBackground = Color(0xFF0D1117);
  static const Color darkCard = Color(0xFF161B22);
  static const Color darkSurfaceVariant = Color(0xFF21262D);
  static const Color darkBorder = Color(0xFF30363D);
  static const Color darkTextPrimary = Color(0xFFE6EDF3);
  static const Color darkTextSecondary = Color(0xFF8B949E);
  static const Color darkPrimary = Color(0xFF2F81F7);
  static const Color darkPrimaryContainer = darkSurfaceVariant;
  static const Color darkSuccess = Color(0xFF3FB950);
  static const Color darkSuccessContainer = darkSurfaceVariant;
  static const Color darkWarning = Color(0xFFD29922);
  static const Color darkWarningContainer = darkSurfaceVariant;
  static const Color darkError = Color(0xFFF85149);
  static const Color darkPurple = Color(0xFFA371F7);
  static const Color darkPurpleContainer = darkSurfaceVariant;
  static const Color darkHighlightChip = darkSurfaceVariant;

  // ── Primary Brand: Royal Delta Navy & Sapphire ──────────────────────────
  static Color primaryColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF1E40AF), // Crisp Royal Navy Blue
      dark: darkPrimary,
      listen: listen,
    );
  }

  // ── Secondary Accent: Ocean Cyan ─────────────────────────────────────────
  static Color secondAppColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF0284C7), // Sapphire Blue
      dark: darkPrimary,
      listen: listen,
    );
  }

  // ── Borders ──────────────────────────────────────────────────────────────
  static Color borderColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFE2E8F0), // Clean Crisp Slate Border
      dark: darkBorder,
      listen: listen,
    );
  }

  // ── Scaffold Background: Clean Modern Light Slate ────────────────────────
  static Color scaffoldColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFF1F5F9), // Modern Crisp Slate Background
      dark: darkPaletteBackground,
      listen: listen,
    );
  }

  // ── Card & Container Background ──────────────────────────────────────────
  static Color cardColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFFFFFFF), // Pure White Card
      dark: darkCard,
      listen: listen,
    );
  }

  static Color cardSurfaceColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFF8FAFC),
      dark: darkSurfaceVariant,
      listen: listen,
    );
  }

  // ── Form Field Fill ──────────────────────────────────────────────────────
  static Color textFormFillColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFFFFFFF), // Pure White
      dark: darkCard,
      listen: listen,
    );
  }

  // ── Hint Text ────────────────────────────────────────────────────────────
  static Color hintColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF94A3B8), // Slate 400
      dark: darkTextSecondary,
      listen: listen,
    );
  }

  static Color backColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: Colors.black,
      dark: Colors.black,
      listen: listen,
    );
  }

  static Color deepColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF0F172A),
      dark: darkPaletteBackground,
      listen: listen,
    );
  }

  static Color deepIndigoColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF1E40AF),
      dark: darkPrimary,
      listen: listen,
    );
  }

  static Color accentPurpleColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF2563EB),
      dark: darkPrimary,
      listen: listen,
    );
  }

  static Color accentIndigoColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF0284C7),
      dark: darkPrimary,
      listen: listen,
    );
  }

  // ── Dark/Muted Text (Secondary text, subtitles, descriptions) ────────────
  static Color darkTextColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF64748B), // Slate 500 (Clean, clear muted text)
      dark: darkTextSecondary,
      listen: listen,
    );
  }

  static Color greyColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF64748B),
      dark: darkTextSecondary,
      listen: listen,
    );
  }

  // ── Primary Headings & Field Titles (High Contrast Dark Slate) ───────────
  static Color titleFormFiledColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF0F172A), // Crisp Dark Slate 900 (High contrast)
      dark: darkTextPrimary,
      listen: listen,
    );
  }

  static Color whiteColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFFFFFFF),
      dark: darkTextPrimary,
      listen: listen,
    );
  }

  // ── Form Field Borders ───────────────────────────────────────────────────
  static Color textFormBorderColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFCBD5E1), // Slate 300 (Visible, clean border)
      dark: darkBorder,
      listen: listen,
    );
  }

  // ── Text input typed text color ──────────────────────────────────────────
  static Color textFormColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF0F172A), // Crisp Dark Slate 900
      dark: darkTextPrimary,
      listen: listen,
    );
  }

  static Color appBarTextColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF0F172A),
      dark: darkTextPrimary,
      listen: listen,
    );
  }

  static Color appBarColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFFFFFFF),
      dark: darkPaletteBackground,
      listen: listen,
    );
  }

  static Color buttonTextColor(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFFFFFFF),
      dark: darkTextPrimary,
      listen: listen,
    );
  }

  // ── Static Palette Constants ──────────────────────────────────────────────
  static const Color royalNavy = Color(0xFF1E40AF); // Primary Brand Navy
  static const Color deltaBlue = Color(0xFF2563EB); // Vibrant Delta Blue
  static const Color oceanBlue = Color(0xFF0284C7); // Sapphire
  static const Color skyBlue = Color(0xFF0EA5E9); // Sky Accent
  static const Color lightBg = Color(0xFFF1F5F9); // Light Slate Background
  static const Color lightCard = Color(0xFFFFFFFF); // Clean White Card
  static const Color darkBackground = darkPaletteBackground;
  static const Color darkCardBackground = Color(
    0xFF161B22,
  ); // Slate Card (Dark mode)
  static const Color textMain = Color(0xFF0F172A); // Main Heading Dark Text
  static const Color textMuted = Color(0xFF64748B); // Subtitle Slate Text
  static const Color emeraldTeal = Color(0xFF10B981); // Emerald Success
  static const Color mintTeal = Color(0xFF059669); // Deep Mint
  static const Color warningOrange = Color(0xFFD97706); // Amber Alert
  static const Color roseDanger = Color(0xFFDC2626); // Crimson Red

  // ── Restored Aliases for Backward Compatibility ────────────────────────────
  static const Color royalIndigo = royalNavy;
  static const Color cyanLight = skyBlue;
  static const Color purpleAccent = deltaBlue;
  static const Color electricCyan = oceanBlue;
  static const Color indigoLight = Color(0xFF3B82F6);
  static const Color darkSurface = darkCardBackground;

  // ── ERP Adaptive Palette ──────────────────────────────────────────────────
  // Shared by the two-mode (light/dark) ERP experience used on Daily Movement,
  // Daily Invoices, Reports and Company Profile. Every token resolves from the
  // active [AppThemeCubit] theme so the content follows the app appearance.
  static Color erpBackground(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFF1F5F9),
      dark: darkPaletteBackground,
      listen: listen,
    );
  }

  static Color erpCard(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFFFFFFF),
      dark: darkCard,
      listen: listen,
    );
  }

  static Color erpSurface(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFF8FAFC),
      dark: darkSurfaceVariant,
      listen: listen,
    );
  }

  static Color erpSurfaceHigh(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFE2E8F0),
      dark: darkSurfaceVariant,
      listen: listen,
    );
  }

  static Color erpBorder(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFE2E8F0),
      dark: darkBorder,
      listen: listen,
    );
  }

  static Color erpBorderSoft(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFEEF2F7),
      dark: darkBorder,
      listen: listen,
    );
  }

  /// Subtle elevation used on content cards in light mode only.
  static List<BoxShadow> erpCardShadow(
    BuildContext context, {
    bool listen = true,
  }) {
    return AppTheme.getByTheme(
      context,
      light: const [
        BoxShadow(
          color: Color(0x0D0F172A),
          blurRadius: 14,
          offset: Offset(0, 4),
        ),
      ],
      dark: const <BoxShadow>[],
      listen: listen,
    );
  }

  static Color erpPrimary(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF0284C7),
      dark: darkPrimary,
      listen: listen,
    );
  }

  static Color erpPrimaryDeep(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF0369A1),
      dark: darkPrimary,
      listen: listen,
    );
  }

  static Color erpOnPrimary(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFFFFFFF),
      dark: darkTextPrimary,
      listen: listen,
    );
  }

  static Color erpGreen(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF059669),
      dark: darkSuccess,
      listen: listen,
    );
  }

  static Color erpAmber(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFD97706),
      dark: darkWarning,
      listen: listen,
    );
  }

  static Color erpPurple(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF7C3AED),
      dark: darkPurple,
      listen: listen,
    );
  }

  static Color erpRed(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFFDC2626),
      dark: darkError,
      listen: listen,
    );
  }

  static Color erpTextPrimary(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF0F172A),
      dark: darkTextPrimary,
      listen: listen,
    );
  }

  static Color erpTextSecondary(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF334155),
      dark: darkTextSecondary,
      listen: listen,
    );
  }

  static Color erpTextMuted(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF64748B),
      dark: darkTextSecondary,
      listen: listen,
    );
  }

  static Color erpTextSubtle(BuildContext context, {bool listen = true}) {
    return AppTheme.getByTheme(
      context,
      light: const Color(0xFF94A3B8),
      dark: darkTextSecondary,
      listen: listen,
    );
  }
}

/// Semantic accent tones used by ERP mock data and catalog definitions.
///
/// Storing the tone instead of a fixed color lets icons, badges, borders and
/// highlights resolve to the right contrast for the active theme.
enum ErpAccent {
  primary,
  green,
  amber,
  purple,
  red;

  Color resolve(BuildContext context) {
    switch (this) {
      case ErpAccent.primary:
        return AppColor.erpPrimary(context);
      case ErpAccent.green:
        return AppColor.erpGreen(context);
      case ErpAccent.amber:
        return AppColor.erpAmber(context);
      case ErpAccent.purple:
        return AppColor.erpPurple(context);
      case ErpAccent.red:
        return AppColor.erpRed(context);
    }
  }
}
