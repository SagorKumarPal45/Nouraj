import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Metric card & hero gradients — always 135° two-stop linear.
class AppGradients {
  AppGradients._();

  static const Alignment _begin = Alignment.topLeft;
  static const Alignment _end = Alignment.bottomRight;

  static const LinearGradient heroGradient = LinearGradient(
    begin: _begin,
    end: _end,
    colors: [AppColors.primary, AppColors.primaryDark],
  );

  static const LinearGradient cardGradientTemp = LinearGradient(
    begin: _begin,
    end: _end,
    colors: [Color(0xFFFFCDD2), Color(0xFFE57373)],
  );

  static const LinearGradient cardGradientHumidity = LinearGradient(
    begin: _begin,
    end: _end,
    colors: [Color(0xFFBBDEFB), Color(0xFF64B5F6)],
  );

  static const LinearGradient cardGradientSoil = LinearGradient(
    begin: _begin,
    end: _end,
    colors: [Color(0xFFD7CCC8), Color(0xFFA1887F)],
  );

  static const LinearGradient cardGradientRain = LinearGradient(
    begin: _begin,
    end: _end,
    colors: [Color(0xFFB3E5FC), Color(0xFF4FC3F7)],
  );

  static const LinearGradient cardGradientPump = LinearGradient(
    begin: _begin,
    end: _end,
    colors: [Color(0xFFC5CAE9), Color(0xFF7986CB)],
  );

  static const LinearGradient cardGradientPh = LinearGradient(
    begin: _begin,
    end: _end,
    colors: [Color(0xFFE1BEE7), Color(0xFFBA68C8)],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.secondary, AppColors.primaryDark],
  );

  static LinearGradient headerFade(bool dark) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary.withValues(alpha: dark ? 0.55 : 0.22),
          dark ? AppColors.backgroundDark : AppColors.background,
        ],
      );
}
