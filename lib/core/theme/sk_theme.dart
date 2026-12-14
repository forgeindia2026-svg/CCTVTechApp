import 'package:flutter/material.dart';
import 'sk_colors.dart';
import 'sk_radius.dart';
import 'sk_typography.dart';

abstract class SkTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: SkColors.primary,
        onPrimary: SkColors.onPrimary,
        primaryContainer: SkColors.primaryContainer,
        onPrimaryContainer: SkColors.onPrimaryContainer,
        secondary: SkColors.secondary,
        onSecondary: SkColors.onSecondary,
        secondaryContainer: SkColors.secondaryContainer,
        onSecondaryContainer: SkColors.onSecondaryContainer,
        tertiary: SkColors.tertiary,
        onTertiary: SkColors.onTertiary,
        error: SkColors.error,
        onError: SkColors.onError,
        surface: SkColors.surface,
        onSurface: SkColors.onSurface,
        surfaceContainerHighest: SkColors.surfaceVariant,
        onSurfaceVariant: SkColors.onSurfaceVariant,
        outline: SkColors.outline,
        outlineVariant: SkColors.outlineVariant,
      ),
      scaffoldBackgroundColor: SkColors.background,
      cardTheme: CardThemeData(
        color: SkColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: SkRadius.borderLg,
          side: const BorderSide(color: SkColors.outlineVariant),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: SkColors.surface,
        foregroundColor: SkColors.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SkColors.primary,
          foregroundColor: SkColors.onPrimary,
          shape: const RoundedRectangleBorder(
            borderRadius: SkRadius.borderMd,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: SkTypography.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SkColors.primary,
          side: const BorderSide(color: SkColors.outline),
          shape: const RoundedRectangleBorder(
            borderRadius: SkRadius.borderMd,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: SkTypography.labelLarge,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: SkTypography.displayLarge,
        displayMedium: SkTypography.displayMedium,
        titleLarge: SkTypography.titleLarge,
        titleMedium: SkTypography.titleMedium,
        bodyLarge: SkTypography.bodyLarge,
        bodyMedium: SkTypography.bodyMedium,
        labelLarge: SkTypography.labelLarge,
        labelSmall: SkTypography.labelSmall,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: Color(0xFF0284C7), // Sky Blue 600
        onPrimary: Colors.white,
        primaryContainer: Color(0xFFE0F2FE),
        onPrimaryContainer: Color(0xFF0369A1),
        secondary: Color(0xFF64748B), // Slate 500
        onSecondary: Colors.white,
        secondaryContainer: Color(0xFFF1F5F9),
        onSecondaryContainer: Color(0xFF1E293B),
        tertiary: Color(0xFF0D9488), // Teal 600
        onTertiary: Colors.white,
        error: SkColors.error,
        onError: Colors.white,
        surface: Colors.white,
        onSurface: Color(0xFF0F172A), // Slate 900
        surfaceContainerHighest: Color(0xFFF8FAFC),
        onSurfaceVariant: Color(0xFF475569), // Slate 600
        outline: Color(0xFFCBD5E1), // Slate 300
        outlineVariant: Color(0xFFE2E8F0), // Slate 200
      ),
      scaffoldBackgroundColor: const Color(0xFFF1F5F9), // Slate 100
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: SkRadius.borderLg,
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF0F172A),
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Color(0xFF0F172A)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: Color(0xFF0284C7),
        unselectedItemColor: Color(0xFF64748B),
        elevation: 8,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE2E8F0),
        thickness: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0284C7),
          foregroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: SkRadius.borderMd,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: SkTypography.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF0284C7),
          side: const BorderSide(color: Color(0xFFCBD5E1)),
          shape: const RoundedRectangleBorder(
            borderRadius: SkRadius.borderMd,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: SkTypography.labelLarge,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
        displayMedium: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: Color(0xFF1E293B)),
        bodyMedium: TextStyle(color: Color(0xFF334155)),
        labelLarge: SkTypography.labelLarge,
        labelSmall: TextStyle(color: Color(0xFF64748B)),
      ),
    );
  }
}
