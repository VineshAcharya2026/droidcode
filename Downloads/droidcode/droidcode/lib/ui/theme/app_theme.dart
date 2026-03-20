import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Convenience: JetBrains Mono via google_fonts
TextStyle get _jetBrainsMono => GoogleFonts.jetBrainsMono();

class AppColors {
  // ── Core Background ─────────────────────────────────────────────
  static const bg0 = Color(0xFF1E1E1E); // Editor background
  static const bg1 = Color(0xFF252526); // Sidebar background
  static const bg2 = Color(0xFF2D2D2D); // Panel background
  static const bg3 = Color(0xFF3C3C3C); // Hover state
  static const bg4 = Color(0xFF094771); // Selection / active

  // ── Title / Tab Bar ─────────────────────────────────────────────
  static const titleBar     = Color(0xFF3C3C3C);
  static const tabActive    = Color(0xFF1E1E1E);
  static const tabInactive  = Color(0xFF2D2D2D);
  static const tabBorder    = Color(0xFF252526);

  // ── Activity Bar ────────────────────────────────────────────────
  static const activityBar        = Color(0xFF333333);
  static const activityBarActive  = Color(0xFFFFFFFF);
  static const activityBarInactive= Color(0xFF858585);

  // ── Status Bar ──────────────────────────────────────────────────
  static const statusBar     = Color(0xFF007ACC);
  static const statusBarText = Color(0xFFFFFFFF);

  // ── Text ────────────────────────────────────────────────────────
  static const textPrimary   = Color(0xFFCCCCCC);
  static const textSecondary = Color(0xFF858585);
  static const textMuted     = Color(0xFF6B6B6B);
  static const textDisabled  = Color(0xFF4D4D4D);

  // ── Syntax ──────────────────────────────────────────────────────
  static const syntaxBlue   = Color(0xFF569CD6);
  static const syntaxGreen  = Color(0xFF6A9955);
  static const syntaxOrange = Color(0xFFCE9178);
  static const syntaxYellow = Color(0xFFDCDCAA);
  static const syntaxCyan   = Color(0xFF4EC9B0);
  static const syntaxPurple = Color(0xFFC586C0);

  // ── File Tree ───────────────────────────────────────────────────
  static const fileFolder = Color(0xFFE8AB70);
  static const fileJs     = Color(0xFFF7DF1E);
  static const fileTs     = Color(0xFF007ACC);
  static const filePy     = Color(0xFF3572A5);
  static const fileDart   = Color(0xFF00B4AB);
  static const fileHtml   = Color(0xFFE34C26);
  static const fileCss    = Color(0xFF563D7C);

  // ── Accents ─────────────────────────────────────────────────────
  static const accent       = Color(0xFF007ACC);
  static const accentHover  = Color(0xFF1A8AD4);
  static const error        = Color(0xFFF44747);
  static const warning      = Color(0xFFFF8C00);
  static const success      = Color(0xFF89D185);
  static const info         = Color(0xFF75BEFF);

  // ── Borders / Dividers ──────────────────────────────────────────
  static const border     = Color(0xFF3C3C3C);
  static const borderFaint= Color(0xFF2D2D2D);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bg0,
      primaryColor: AppColors.accent,
      colorScheme: const ColorScheme.dark(
        primary:   AppColors.accent,
        secondary: AppColors.syntaxCyan,
        surface:   AppColors.bg1,
        error:     AppColors.error,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        bodyMedium: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        bodySmall:  const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        labelMedium: GoogleFonts.jetBrainsMono(
          color: AppColors.textPrimary, fontSize: 13,
        ),
      ),
      dividerColor: AppColors.border,
      iconTheme: const IconThemeData(color: AppColors.activityBarInactive, size: 20),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(const Color(0xFF424242)),
        radius: const Radius.circular(4),
        thickness: WidgetStateProperty.all(6),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: const Color(0xFF3A3D41),
          borderRadius: BorderRadius.circular(4),
        ),
        textStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
    );
  }
}

// ─── Monospace text style used across the app ──────────────────────
TextStyle monoStyle({
  double size = 13,
  Color color = AppColors.textPrimary,
  FontWeight weight = FontWeight.normal,
}) {
  return GoogleFonts.jetBrainsMono(
    fontSize: size,
    color: color,
    fontWeight: weight,
    height: 1.5,
  );
}
