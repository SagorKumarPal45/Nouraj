import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Poppins typography scale with tabular figures for live sensor readouts.
class AppTypography {
  AppTypography._();

  static TextTheme textTheme({bool dark = false}) {
    final base = GoogleFonts.poppinsTextTheme();
    final primary = dark ? Colors.white : AppColors.textPrimary;
    final secondary = dark ? Colors.white70 : AppColors.textSecondary;

    return base.copyWith(
      displayLarge: GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: primary,
        height: 1.2,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: primary,
        height: 1.25,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      titleMedium: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: primary,
      ),
      bodyLarge: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      bodyMedium: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: secondary,
      ),
      labelSmall: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        color: secondary,
      ),
    );
  }

  /// Large live value — tabular figures prevent digit jitter on MQTT updates.
  static TextStyle numericDisplay({Color? color, bool dark = false}) {
    return GoogleFonts.poppins(
      fontSize: 36,
      fontWeight: FontWeight.w700,
      color: color ?? (dark ? Colors.white : AppColors.textPrimary),
      height: 1.1,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle monoClock({Color? color}) {
    return GoogleFonts.poppins(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: color ?? AppColors.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
