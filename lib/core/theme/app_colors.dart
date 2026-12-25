import 'package:flutter/material.dart';

/// Design System colors — Teal palette (coolors: 134e4a-0f766e-14b8a6-2dd4bf-99f6e4).
/// Dark mode is intentionally softened (teal-dark, not near-black).
class AppColors {
  AppColors._();

  // ── Primary Brand Colors ──────────────────────────────────
  static const Color primary = Color(0xFF0F766E);
  static const Color primaryContainer = Color(0xFF14B8A6);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF042F2E);

  // ── Secondary Colors ──────────────────────────────────────
  static const Color secondary = Color(0xFF0D9488);
  static const Color secondaryContainer = Color(0xFFCCFBF1);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onSecondaryContainer = Color(0xFF134E4A);

  // ── Tertiary Colors ────────────────────────────────────────
  static const Color tertiary = Color(0xFF2DD4BF);
  static const Color tertiaryContainer = Color(0xFF99F6E4);
  static const Color onTertiary = Color(0xFF042F2E);
  static const Color onTertiaryContainer = Color(0xFF134E4A);

  // ── Light Surface & Background ─────────────────────────────
  static const Color background = Color(0xFFF6FFFE);
  static const Color surface = Color(0xFFF6FFFE);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEEFAF8);
  static const Color surfaceContainer = Color(0xFFE3F5F2);
  static const Color surfaceContainerHigh = Color(0xFFD8EFEB);
  static const Color surfaceContainerHighest = Color(0xFFCCEAE5);
  static const Color surfaceTint = Color(0xFF0F766E);

  // ── Dark Surface & Background (teal-dark, softened) ────────
  static const Color darkBackground = Color(0xFF102B29);
  static const Color darkSurface = Color(0xFF102B29);
  static const Color darkSurfaceContainerLowest = Color(0xFF0D2422);
  static const Color darkSurfaceContainerLow = Color(0xFF13403D);
  static const Color darkSurfaceContainer = Color(0xFF164B47);
  static const Color darkSurfaceContainerHigh = Color(0xFF1A5854);
  static const Color darkSurfaceContainerHighest = Color(0xFF1F6661);

  // ── On-Surface ─────────────────────────────────────────────
  static const Color onSurface = Color(0xFF132A28);
  static const Color onSurfaceVariant = Color(0xFF3F5F5C);
  static const Color darkOnSurface = Color(0xFFEAF9F7);
  static const Color darkOnSurfaceVariant = Color(0xFFA8D4CF);

  // ── Outline ────────────────────────────────────────────────
  static const Color outline = Color(0xFF5F7F7C);
  static const Color outlineVariant = Color(0xFFB7D9D5);
  static const Color darkOutline = Color(0xFF7BAAA5);
  static const Color darkOutlineVariant = Color(0xFF2E5F5B);

  // ── Error ──────────────────────────────────────────────────
  static const Color error = Color(0xFFDC2626);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color onErrorContainer = Color(0xFF7F1D1D);

  // ── Inverse ────────────────────────────────────────────────
  static const Color inverseSurface = Color(0xFF1C3A38);
  static const Color inverseOnSurface = Color(0xFFEAF9F7);
  static const Color inversePrimary = Color(0xFF5EEAD4);

  // ── Status Colors ──────────────────────────────────────────
  static const Color statusPlanned = Color(0xFF94A3B8);
  static const Color statusOnTrack = Color(0xFF14B8A6); // aligned to teal brand
  static const Color statusUrgent = Color(0xFFF59E0B);
  static const Color statusCritical = Color(0xFFEF4444);
  static const Color statusCompleted = Color(0xFF10B981);

  // ── Gradients ──────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14B8A6), Color(0xFF0F766E)],
  );

  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14B8A6), Color(0xFF0F766E)],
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
