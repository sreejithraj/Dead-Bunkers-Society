import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// All app colors in one place.
/// STRICT RULE: No blue, no purple — blacks, dark greys, white, and functional colors only.
class AppColors {
  AppColors._();

  // ── Backgrounds ──
  static const Color scaffoldBg = Color(0xFF000000);
  static const Color cardBg = Color(0xFF111111);
  static const Color cardBgElevated = Color(0xFF1A1A1A);
  static const Color navBarBg = Color(0xFF0A0A0A);
  static const Color inputFill = Color(0xFF1A1A1A);

  // ── Borders & Dividers ──
  static const Color divider = Color(0xFF2A2A2A);
  static const Color border = Color(0xFF333333);
  static const Color borderLight = Color(0xFF444444);

  // ── Text ──
  static const Color primaryText = Color(0xFFFFFFFF);
  static const Color secondaryText = Color(0xFF999999);
  static const Color subtleText = Color(0xFF666666);
  static const Color disabledText = Color(0xFF444444);

  // ── Accents (neutral greys only) ──
  static const Color accent = Color(0xFFB0B0B0);
  static const Color accentLight = Color(0xFFD0D0D0);

  // ── Functional Colors ──
  static const Color presentGreen = Color(0xFF4CAF50);
  static const Color presentGreenDark = Color(0xFF1B3A1D);
  static const Color absentRed = Color(0xFFF44336);
  static const Color absentRedDark = Color(0xFF3A1B1B);
  static const Color warningAmber = Color(0xFFFFA726);
  static const Color safeGreen = Color(0xFF81C784);

  // ── Progress ──
  static const Color progressTrack = Color(0xFF2A2A2A);
  static const Color progressFill = Color(0xFFFFFFFF);
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.scaffoldBg,
      canvasColor: AppColors.scaffoldBg,
      cardColor: AppColors.cardBg,

      // ── Manual ColorScheme — NO fromSeed to avoid blue/purple ──
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: AppColors.primaryText,
        onPrimary: AppColors.scaffoldBg,
        secondary: AppColors.accent,
        onSecondary: AppColors.scaffoldBg,
        surface: AppColors.cardBg,
        onSurface: AppColors.primaryText,
        error: AppColors.absentRed,
        onError: AppColors.primaryText,
        outline: AppColors.border,
        outlineVariant: AppColors.divider,
        surfaceContainerHighest: AppColors.cardBgElevated,
      ),

      // ── AppBar ──
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.scaffoldBg,
        foregroundColor: AppColors.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          color: AppColors.primaryText,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),

      // ── Bottom Navigation ──
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.navBarBg,
        selectedItemColor: AppColors.primaryText,
        unselectedItemColor: AppColors.subtleText,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
        ),
      ),

      // ── Card ──
      cardTheme: CardThemeData(
        color: AppColors.cardBg,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.divider, width: 1),
        ),
      ),

      // ── Divider ──
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 0,
      ),

      // ── Text ──
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: AppColors.primaryText,
          fontSize: 48,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
        ),
        headlineLarge: TextStyle(
          color: AppColors.primaryText,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        headlineMedium: TextStyle(
          color: AppColors.primaryText,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: AppColors.primaryText,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: AppColors.primaryText,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: TextStyle(
          color: AppColors.secondaryText,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(
          color: AppColors.primaryText,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        bodyMedium: TextStyle(
          color: AppColors.secondaryText,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        bodySmall: TextStyle(
          color: AppColors.subtleText,
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
        labelLarge: TextStyle(
          color: AppColors.primaryText,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        labelSmall: TextStyle(
          color: AppColors.subtleText,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),

      // ── Input ──
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        hintStyle: const TextStyle(color: AppColors.subtleText),
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      // ── Icon ──
      iconTheme: const IconThemeData(
        color: AppColors.secondaryText,
        size: 22,
      ),

      // ── Chip ──
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cardBg,
        selectedColor: AppColors.primaryText,
        disabledColor: AppColors.cardBg,
        labelStyle: const TextStyle(
          color: AppColors.secondaryText,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.scaffoldBg,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: AppColors.divider),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),

      // ── FloatingActionButton ──
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryText,
        foregroundColor: AppColors.scaffoldBg,
        elevation: 0,
        shape: CircleBorder(),
      ),

      // ── Splash / Highlight ──
      splashColor: AppColors.accent.withValues(alpha: 0.08),
      highlightColor: AppColors.accent.withValues(alpha: 0.05),
    );
  }
}
