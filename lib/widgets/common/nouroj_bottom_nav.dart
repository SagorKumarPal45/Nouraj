import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Floating pill bottom nav — active pill slides, icon lifts, label fades in.
class NourojBottomNav extends StatelessWidget {
  const NourojBottomNav({
    super.key,
    required this.index,
    required this.onTap,
    this.notificationBadge = false,
  });

  final int index;
  final ValueChanged<int> onTap;
  final bool notificationBadge;

  static const _items = [
    (Icons.dashboard_outlined, Icons.dashboard_rounded, 'Home'),
    (Icons.show_chart_outlined, Icons.show_chart_rounded, 'History'),
    (Icons.devices_other_outlined, Icons.devices_other_rounded, 'Devices'),
    (Icons.notifications_outlined, Icons.notifications_rounded, 'Alerts'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final barWidth = width - AppSpacing.screenH * 2;
    final itemW = barWidth / _items.length;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          0,
          AppSpacing.screenH,
          AppSpacing.md,
        ),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sheet),
            boxShadow: isDark ? AppShadows.softDark() : AppShadows.soft(),
          ),
          child: Stack(
            children: [
              // motion: 250ms easeInOutCubic sliding active pill
              AnimatedPositioned(
                duration: AppMotion.banner,
                curve: AppMotion.navCurve,
                left: itemW * index + 6,
                top: 8,
                bottom: 8,
                width: itemW - 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < _items.length; i++)
                    Expanded(
                      child: _NavItem(
                        outline: _items[i].$1,
                        filled: _items[i].$2,
                        label: _items[i].$3,
                        selected: index == i,
                        showBadge: i == 3 && notificationBadge,
                        onTap: () => onTap(i),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.outline,
    required this.filled,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showBadge = false,
  });

  final IconData outline;
  final IconData filled;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: SizedBox(
          height: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // motion: 220ms icon lift + morph
              AnimatedContainer(
                duration: AppMotion.navIcon,
                curve: AppMotion.navCurve,
                transform: Matrix4.translationValues(0, selected ? -4 : 0, 0),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedSwitcher(
                      duration: AppMotion.navIcon,
                      child: Icon(
                        selected ? filled : outline,
                        key: ValueKey(selected),
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: 24,
                      ),
                    ),
                    if (showBadge)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              AnimatedOpacity(
                duration: AppMotion.navIcon,
                opacity: selected ? 1 : 0,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Side rail for tablet/web (>1024).
class NourojNavRail extends StatelessWidget {
  const NourojNavRail({
    super.key,
    required this.index,
    required this.onTap,
    this.notificationBadge = false,
  });

  final int index;
  final ValueChanged<int> onTap;
  final bool notificationBadge;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: index,
      onDestinationSelected: onTap,
      labelType: NavigationRailLabelType.all,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      indicatorColor: AppColors.primary.withValues(alpha: 0.15),
      selectedIconTheme: const IconThemeData(color: AppColors.primary),
      destinations: [
        const NavigationRailDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard_rounded),
          label: Text('Home'),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.show_chart_outlined),
          selectedIcon: Icon(Icons.show_chart_rounded),
          label: Text('History'),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.devices_other_outlined),
          selectedIcon: Icon(Icons.devices_other_rounded),
          label: Text('Devices'),
        ),
        NavigationRailDestination(
          icon: Badge(
            isLabelVisible: notificationBadge,
            smallSize: 8,
            child: const Icon(Icons.notifications_outlined),
          ),
          selectedIcon: Badge(
            isLabelVisible: notificationBadge,
            smallSize: 8,
            child: const Icon(Icons.notifications_rounded),
          ),
          label: const Text('Alerts'),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: Text('Profile'),
        ),
      ],
    );
  }
}
