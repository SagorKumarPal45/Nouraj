import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Soft elevation shadows — never use default Material elevation.
class AppShadows {
  AppShadows._();

  static List<BoxShadow> soft({Color? color}) => [
        BoxShadow(
          color: (color ?? AppColors.primary).withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> softDark() => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.35),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> glow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.45),
          blurRadius: 16,
          spreadRadius: 1,
        ),
      ];
}
