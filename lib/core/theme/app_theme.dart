import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// App theme translating the Stitch design system to Flutter ThemeData.
/// Supports both Light and Dark modes.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final textTheme = GoogleFonts.interTextTheme();
    return _buildTheme(textTheme, Brightness.light);
  }

  static ThemeData get darkTheme {
    final textTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);
    return _buildTheme(textTheme, Brightness.dark);
  }

  static ThemeData _buildTheme(TextTheme textTheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    final onSurf = isDark ? AppColors.darkOnSurface : AppColors.onSurface;
    final onSurfVar = isDark ? AppColors.darkOnSurfaceVariant : AppColors.onSurfaceVariant;
    final surfLowest = isDark ? AppColors.darkSurfaceContainerLowest : AppColors.surfaceContainerLowest;
    final surfLow = isDark ? AppColors.darkSurfaceContainerLow : AppColors.surfaceContainerLow;
    final surfContainer = isDark ? AppColors.darkSurfaceContainer : AppColors.surfaceContainer;
    final surfHigh = isDark ? AppColors.darkSurfaceContainerHigh : AppColors.surfaceContainerHigh;
    final surfHighest = isDark ? AppColors.darkSurfaceContainerHighest : AppColors.surfaceContainerHighest;
    final outln = isDark ? AppColors.darkOutline : AppColors.outline;
    final outlnVar = isDark ? AppColors.darkOutlineVariant : AppColors.outlineVariant;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primary,
      primaryContainer: AppColors.primaryContainer,
      onPrimary: AppColors.onPrimary,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.secondary,
      secondaryContainer: isDark ? const Color(0xFF2C3F65) : AppColors.secondaryContainer,
      onSecondary: AppColors.onSecondary,
      onSecondaryContainer: isDark ? const Color(0xFFD0DFFF) : AppColors.onSecondaryContainer,
      tertiary: AppColors.tertiary,
      tertiaryContainer: AppColors.tertiaryContainer,
      onTertiary: AppColors.onTertiary,
      onTertiaryContainer: AppColors.onTertiaryContainer,
      surface: bg,
      onSurface: onSurf,
      surfaceContainerLowest: surfLowest,
      surfaceContainerLow: surfLow,
      surfaceContainer: surfContainer,
      surfaceContainerHigh: surfHigh,
      surfaceContainerHighest: surfHighest,
      error: AppColors.error,
      errorContainer: isDark ? const Color(0xFF93000A) : AppColors.errorContainer,
      onError: AppColors.onError,
      onErrorContainer: isDark ? const Color(0xFFFFDAD6) : AppColors.onErrorContainer,
      outline: outln,
      outlineVariant: outlnVar,
      inverseSurface: isDark ? AppColors.inverseOnSurface : AppColors.inverseSurface,
      onInverseSurface: isDark ? AppColors.inverseSurface : AppColors.inverseOnSurface,
      inversePrimary: AppColors.inversePrimary,
      surfaceTint: AppColors.surfaceTint,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          letterSpacing: -0.02 * 57,
          fontWeight: FontWeight.w800,
          color: onSurf,
        ),
        displayMedium: textTheme.displayMedium?.copyWith(
          letterSpacing: -0.02 * 45,
          fontWeight: FontWeight.w800,
          color: onSurf,
        ),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: onSurf,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: onSurf,
        ),
        titleSmall: textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w500,
          color: onSurf,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(height: 1.5, color: onSurf),
        bodyMedium: textTheme.bodyMedium?.copyWith(height: 1.5, color: onSurf),
        labelLarge: textTheme.labelLarge?.copyWith(color: onSurfVar),
        labelMedium: textTheme.labelMedium?.copyWith(color: onSurfVar),
        labelSmall: textTheme.labelSmall?.copyWith(color: onSurfVar),
      ),
      scaffoldBackgroundColor: bg,
      cardTheme: CardThemeData(
        color: surfLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surfLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: onSurf,
        ),
        iconTheme: IconThemeData(color: onSurfVar),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.onPrimary,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: const BorderSide(color: AppColors.primary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.primary.withAlpha(50), width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: textTheme.bodyMedium?.copyWith(color: onSurfVar),
        hintStyle: textTheme.bodyMedium?.copyWith(color: onSurfVar.withAlpha(150)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfLowest,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: onSurfVar,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      dividerTheme: DividerThemeData(
        color: outlnVar.withAlpha(40),
        thickness: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfLow,
        selectedColor: AppColors.primary,
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: const StadiumBorder(),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? AppColors.onPrimary : outln;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? AppColors.primary : surfHigh;
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? surfHigh : AppColors.inverseSurface,
        contentTextStyle: TextStyle(color: isDark ? onSurf : AppColors.inverseOnSurface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
