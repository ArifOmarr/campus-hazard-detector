import 'package:flutter/material.dart';
import '../models/hazard_detection_result.dart';

/// Centralized design tokens so every screen stays visually consistent:
/// white background, green "safe" theme, red/yellow severity accents,
/// clean cards, minimal buttons.
class AppColors {
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF7F9F7);
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color primaryGreenLight = Color(0xFFE8F5E9);
  static const Color textDark = Color(0xFF1B1B1B);
  static const Color textMuted = Color(0xFF6B6B6B);
  static const Color border = Color(0xFFE0E0E0);

  static const Color severityLow = Color(0xFF2E7D32); // green
  static const Color severityLowBg = Color(0xFFE8F5E9);
  static const Color severityMedium = Color(0xFFB58900); // yellow/amber
  static const Color severityMediumBg = Color(0xFFFFF8E1);
  static const Color severityHigh = Color(0xFFC62828); // red
  static const Color severityHighBg = Color(0xFFFFEBEE);
  static const Color severityUnknown = Color(0xFF616161);
  static const Color severityUnknownBg = Color(0xFFF0F0F0);
}

class SeverityStyle {
  final Color color;
  final Color background;
  final String label;
  final IconData icon;

  const SeverityStyle({
    required this.color,
    required this.background,
    required this.label,
    required this.icon,
  });
}

SeverityStyle styleForSeverity(HazardSeverity severity) {
  switch (severity) {
    case HazardSeverity.low:
      return const SeverityStyle(
        color: AppColors.severityLow,
        background: AppColors.severityLowBg,
        label: 'LOW',
        icon: Icons.check_circle,
      );
    case HazardSeverity.medium:
      return const SeverityStyle(
        color: AppColors.severityMedium,
        background: AppColors.severityMediumBg,
        label: 'MEDIUM',
        icon: Icons.warning_amber_rounded,
      );
    case HazardSeverity.high:
      return const SeverityStyle(
        color: AppColors.severityHigh,
        background: AppColors.severityHighBg,
        label: 'HIGH',
        icon: Icons.dangerous_rounded,
      );
    case HazardSeverity.unknown:
      return const SeverityStyle(
        color: AppColors.severityUnknown,
        background: AppColors.severityUnknownBg,
        label: 'UNKNOWN',
        icon: Icons.help_outline,
      );
  }
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryGreen,
      brightness: Brightness.light,
      surface: AppColors.background,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textDark,
      elevation: 0,
      centerTitle: true,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryGreen,
        side: const BorderSide(color: AppColors.primaryGreen, width: 1.4),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontWeight: FontWeight.bold,
        color: AppColors.textDark,
      ),
      bodyMedium: TextStyle(color: AppColors.textDark),
    ),
  );
}
