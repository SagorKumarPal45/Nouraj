import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Custom animated checkbox — rounded, fills primary, checkmark draws in.
class AnimatedCheckBox extends StatelessWidget {
  const AnimatedCheckBox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      button: true,
      label: 'Remember me',
      child: GestureDetector(
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              // motion: 220ms easeInOutCubic checkbox fill
              duration: AppMotion.navIcon,
              curve: AppMotion.navCurve,
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: value ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: value
                      ? AppColors.primary
                      : AppColors.textSecondary.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: AnimatedOpacity(
                duration: AppMotion.navIcon,
                opacity: value ? 1 : 0,
                child: const Icon(Icons.check, size: 16, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sun↔moon morph toggle for dark mode — not a stock Switch.
class ThemeMorphSwitch extends StatelessWidget {
  const ThemeMorphSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: 'Dark mode',
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          // motion: 250ms easeInOutCubic theme switch
          duration: AppMotion.banner,
          curve: AppMotion.bannerCurve,
          width: 56,
          height: 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            color: value ? AppColors.primaryDark : AppColors.accent.withValues(alpha: 0.35),
          ),
          child: AnimatedAlign(
            duration: AppMotion.banner,
            curve: AppMotion.bannerCurve,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.navIcon,
                child: Icon(
                  value ? Icons.dark_mode_rounded : Icons.wb_sunny_rounded,
                  key: ValueKey(value),
                  size: 16,
                  color: value ? AppColors.primaryDark : AppColors.warning,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedPrefSwitch extends StatelessWidget {
  const AnimatedPrefSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Toggle',
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: AppMotion.banner,
          curve: AppMotion.bannerCurve,
          width: 52,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            color: value ? AppColors.primary : AppColors.textSecondary.withValues(alpha: 0.25),
          ),
          child: AnimatedAlign(
            duration: AppMotion.banner,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
