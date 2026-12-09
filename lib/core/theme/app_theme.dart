import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/app_spacing.dart';

abstract final class AppTheme {
  static final light = _build(
    const ColorScheme.light(
      primary: Color(0xFF0891B2),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE6F6FA),
      onPrimaryContainer: Color(0xFF0F2530),
      surface: Colors.white,
      onSurface: Color(0xFF0F2530),
      onSurfaceVariant: Color(0xFF5B6B75),
      outlineVariant: Color(0xFFD6E4EA),
      surfaceContainerHighest: Color(0xFFDDE5EC),
      error: Color(0xFFE5484D),
      onError: Colors.white,
      errorContainer: Color(0xFFFCE8E8),
      onErrorContainer: Color(0xFFE5484D),
    ),
  );

  static final dark = _build(
    const ColorScheme.dark(
      primary: Color(0xFF22B8D8),
      onPrimary: Color(0xFF0F2530),
      primaryContainer: Color(0xFF17384A),
      onPrimaryContainer: Color(0xFFE6F6FA),
      surface: Color(0xFF0F2530),
      onSurface: Color(0xFFE6F6FA),
      onSurfaceVariant: Color(0xFF9FB3BF),
      outlineVariant: Color(0xFF2A4452),
      surfaceContainerHighest: Color(0xFF1F3A49),
      error: Color(0xFFFF6B70),
      onError: Color(0xFF0F2530),
      errorContainer: Color(0xFF4A1D20),
      onErrorContainer: Color(0xFFFF6B70),
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        selectedColor: scheme.primary,
        showCheckmark: false,
        side: BorderSide(color: scheme.outlineVariant),
        shape: const StadiumBorder(),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.primary,
        textColor: scheme.onPrimary,
      ),
      snackBarTheme:
          const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
