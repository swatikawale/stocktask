import 'package:flutter/material.dart';

/// Centralized Common Color Palette for Light and Dark Themes.
/// To modify app colors in the future, simply update the values in this single file.
class AppColors {
  AppColors._();

  // Dark Theme Palette
  static const Color darkBackground = Color(0xFF0F172A); // Slate 900
  static const Color darkSurface = Color(0xFF1E293B); // Slate 800
  static const Color darkSurfaceCard = Color(0xFF334155); // Slate 700
  static const Color darkCardBorder = Color(0xFF475569); // Slate 600

  // Light Theme Palette
  static const Color lightBackground = Color(0xFFF8FAFC); // Slate 50
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceCard = Color(0xFFF1F5F9); // Slate 100
  static const Color lightCardBorder = Color(0xFFE2E8F0); // Slate 200

  // Financial Accent Colors (Same across themes)
  static const Color gainGreen = Color(0xFF10B981); // Emerald 500
  static const Color gainGreenBg = Color(0x1F10B981);
  static const Color lossRed = Color(0xFFEF4444); // Red 500
  static const Color lossRedBg = Color(0x1FEF4444);
  
  static const Color primaryBlue = Color(0xFF3B82F6); // Blue 500
  static const Color accentCyan = Color(0xFF06B6D4); // Cyan 500
  static const Color accentGold = Color(0xFFF59E0B); // Amber 500
  static const Color accentPurple = Color(0xFF8B5CF6); // Purple 500

  // High Contrast Text Colors
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Crisp white
  static const Color darkTextSecondary = Color(0xFF94A3B8); // Muted slate gray
  static const Color lightTextPrimary = Color(0xFF0F172A); // Deep slate
  static const Color lightTextSecondary = Color(0xFF64748B); // Medium slate gray

  // --- Dynamic Theme Color Helpers ---
  static Color textPrimary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkTextPrimary
          : lightTextPrimary;

  static Color textSecondary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkTextSecondary
          : lightTextSecondary;

  static Color cardBorder(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkCardBorder
          : lightCardBorder;

  static Color surfaceCard(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkSurfaceCard
          : lightSurfaceCard;

  static Color background(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkBackground
          : lightBackground;
}
