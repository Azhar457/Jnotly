import 'package:flutter/material.dart';

/// Design System colors from Stitch "Slate Echo" / "The Executive Planner"
/// Updated with Dark Mode support.
class AppColors {
  AppColors._();

  // ── Primary Brand Colors ──────────────────────────────────
  static const Color primary = Color(0xFF0058BE);
  static const Color primaryContainer = Color(0xFF2170E4);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFFFEFCFF);

  // ── Secondary Colors ──────────────────────────────────────
  static const Color secondary = Color(0xFF495E8A);
  static const Color secondaryContainer = Color(0xFFB6CCFF);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onSecondaryContainer = Color(0xFF405682);

  // ── Tertiary Colors ────────────────────────────────────────
  static const Color tertiary = Color(0xFF924700);
  static const Color tertiaryContainer = Color(0xFFB75B00);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color onTertiaryContainer = Color(0xFFFFFBFF);

  // ── Light Surface & Background ─────────────────────────────
  static const Color background = Color(0xFFF8F9FF);
  static const Color surface = Color(0xFFF8F9FF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEFF4FF);
  static const Color surfaceContainer = Color(0xFFE5EEFF);
  static const Color surfaceContainerHigh = Color(0xFFDCE9FF);
  static const Color surfaceContainerHighest = Color(0xFFD3E4FE);
  static const Color surfaceTint = Color(0xFF005AC2);

  // ── Dark Surface & Background ──────────────────────────────
  static const Color darkBackground = Color(0xFF0B1C30);
  static const Color darkSurface = Color(0xFF0B1C30);
  static const Color darkSurfaceContainerLowest = Color(0xFF0D1F35);
  static const Color darkSurfaceContainerLow = Color(0xFF12263E);
  static const Color darkSurfaceContainer = Color(0xFF172D48);
  static const Color darkSurfaceContainerHigh = Color(0xFF1D3552);
  static const Color darkSurfaceContainerHighest = Color(0xFF233D5D);

  // ── On-Surface ─────────────────────────────────────────────
  static const Color onSurface = Color(0xFF0B1C30);
  static const Color onSurfaceVariant = Color(0xFF424754);
  static const Color darkOnSurface = Color(0xFFE0E6F0);
  static const Color darkOnSurfaceVariant = Color(0xFF9DA4B4);

  // ── Outline ────────────────────────────────────────────────
  static const Color outline = Color(0xFF727785);
  static const Color outlineVariant = Color(0xFFC2C6D6);
  static const Color darkOutline = Color(0xFF8C91A0);
  static const Color darkOutlineVariant = Color(0xFF424754);

  // ── Error ──────────────────────────────────────────────────
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color onErrorContainer = Color(0xFF93000A);

  // ── Inverse ────────────────────────────────────────────────
  static const Color inverseSurface = Color(0xFF213145);
  static const Color inverseOnSurface = Color(0xFFEAF1FF);
  static const Color inversePrimary = Color(0xFFADC6FF);

  // ── Status Colors (from PRD §3.1.2) ────────────────────────
  static const Color statusPlanned = Color(0xFF94A3B8);
  static const Color statusOnTrack = Color(0xFF3B82F6);
  static const Color statusUrgent = Color(0xFFF59E0B);
  static const Color statusCritical = Color(0xFFEF4444);
  static const Color statusCompleted = Color(0xFF10B981);

  // ── Gradient for Splash & CTAs ─────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B82F6), Color(0xFF1E40AF)],
  );

  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryContainer],
  );

  /// Get status color by status name
  static Color getStatusColor(String statusName) {
    switch (statusName.toLowerCase()) {
      case 'planned':
        return statusPlanned;
      case 'on track':
        return statusOnTrack;
      case 'urgent':
        return statusUrgent;
      case 'critical':
        return statusCritical;
      case 'completed':
        return statusCompleted;
      default:
        return statusPlanned;
    }
  }
}
