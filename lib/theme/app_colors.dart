import 'package:flutter/material.dart';

/// Nouroj design-system color tokens — exact hex values from product spec.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryDark = Color(0xFF1B5E20);
  static const Color secondary = Color(0xFF43A047);
  static const Color accent = Color(0xFF81C784);
  static const Color background = Color(0xFFF7FAF8);
  static const Color backgroundDark = Color(0xFF0E1512);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF16211C);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFB8C00);
  static const Color info = Color(0xFF1E88E5);
  static const Color textPrimary = Color(0xFF1B2B20);
  static const Color textSecondary = Color(0xFF5C6F63);
  static const Color glassOverlay = Color(0x26FFFFFF); // rgba(255,255,255,0.15)

  // Metric semantic accents (drive card gradients)
  static const Color temp = Color(0xFFE57373);
  static const Color humidity = Color(0xFF64B5F6);
  static const Color soil = Color(0xFFA1887F);
  static const Color rain = Color(0xFF4FC3F7);
  static const Color pump = Color(0xFF7986CB);
  static const Color ph = Color(0xFFBA68C8);

  static const Color success = accent;
  static const Color online = Color(0xFF43A047);
  static const Color offline = Color(0xFF9E9E9E);
}
