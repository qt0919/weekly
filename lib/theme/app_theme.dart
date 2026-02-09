import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color _seed = Color(0xFF6658FF);
  static const Color _secondary = Color(0xFF00C2B7);
  static const Color _tertiary = Color(0xFFFF9F43);

  static ThemeData lightTheme = _buildTheme(Brightness.light);
  static ThemeData darkTheme = _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme baseScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );

    final ColorScheme scheme = baseScheme.copyWith(
      secondary: _secondary,
      tertiary: _tertiary,
      surface: isDark ? const Color(0xFF0C111C) : baseScheme.surface,
      surfaceTint: isDark ? const Color(0xFF2F4CFF) : baseScheme.surfaceTint,
      surfaceContainerHighest:
          isDark ? const Color(0xFF1B2333) : Colors.white,
      surfaceContainerHigh:
          isDark ? const Color(0xFF151C2B) : baseScheme.surfaceContainerHigh,
      surfaceContainer:
          isDark ? const Color(0xFF121826) : baseScheme.surfaceContainer,
      surfaceContainerLow:
          isDark ? const Color(0xFF0F131F) : const Color(0xFFF7F7FB),
      surfaceContainerLowest:
          isDark ? const Color(0xFF090C16) : baseScheme.surfaceContainerLowest,
    );

    final textTheme = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      textTheme: textTheme,
        scaffoldBackgroundColor:
          isDark ? const Color(0xFF06050C) : const Color(0xFFF5F6FB),
      appBarTheme: AppBarTheme(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor:
            isDark ? scheme.surfaceContainerHighest : const Color(0xFFE3E7FF),
        labelStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: scheme.outline.withValues(alpha: 0.4)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
