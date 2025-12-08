import 'package:flutter/material.dart';
import 'expressive_tokens.dart';

class AppTheme {
  static const Color seedColor = Color(0xFF6750A4);

  /// Build light theme with M3 Expressive tokens
  static ThemeData light({ColorScheme? dynamicScheme}) {
    final colorScheme = dynamicScheme ??
        ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        );

    return _buildTheme(colorScheme);
  }

  /// Build dark theme with M3 Expressive tokens
  static ThemeData dark({ColorScheme? dynamicScheme}) {
    final colorScheme = dynamicScheme ??
        ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        );

    return _buildTheme(colorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,

      // Card theme with expressive radius
      cardTheme: CardThemeData(
        elevation: M3EElevation.level1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(M3ERadius.large),
        ),
      ),

      // FAB with pill shape
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: M3EElevation.level3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(M3ERadius.full),
        ),
      ),

      // Bottom sheet with expressive radius
      bottomSheetTheme: BottomSheetThemeData(
        elevation: M3EElevation.level3,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(M3ERadius.extraLarge),
          ),
        ),
      ),

      // Dialog with expressive radius
      dialogTheme: DialogThemeData(
        elevation: M3EElevation.level3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(M3ERadius.extraLarge),
        ),
      ),

      // Chip with expressive radius
      chipTheme: ChipThemeData(
        elevation: M3EElevation.level0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(M3ERadius.small),
        ),
      ),

      // Input decoration with expressive radius
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(M3ERadius.medium),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(M3ERadius.medium),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(M3ERadius.medium),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(M3ERadius.medium),
          borderSide: BorderSide(
            color: colorScheme.error,
          ),
        ),
      ),

      // App bar with expressive styling
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: M3EElevation.level2,
        backgroundColor: isDark
            ? colorScheme.surface
            : colorScheme.surfaceContainerLowest,
      ),

      // Navigation bar with expressive radius
      navigationBarTheme: NavigationBarThemeData(
        elevation: M3EElevation.level2,
        height: 80,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),

      // Button themes with expressive radius
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: M3EElevation.level1,
          padding: const EdgeInsets.symmetric(
            horizontal: M3ESpacing.lg,
            vertical: M3ESpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(M3ERadius.full),
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: M3ESpacing.lg,
            vertical: M3ESpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(M3ERadius.full),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: M3ESpacing.lg,
            vertical: M3ESpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(M3ERadius.full),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: M3ESpacing.lg,
            vertical: M3ESpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(M3ERadius.full),
          ),
        ),
      ),

      // Icon button with expressive shape
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(M3ERadius.medium),
          ),
        ),
      ),
    );
  }
}
