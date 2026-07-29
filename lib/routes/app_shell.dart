import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/notifications/providers/notifications_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/nouroj_bottom_nav.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(BuildContext context, int index) {
    // Home must always open the dashboard — not a leftover /home/scan WebView.
    if (index == 0) {
      context.go('/home');
      return;
    }
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider) > 0;
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width > 1024;

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NourojNavRail(
              index: navigationShell.currentIndex,
              onTap: (i) => _onTap(context, i),
              notificationBadge: unread,
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NourojBottomNav(
        index: navigationShell.currentIndex,
        onTap: (i) => _onTap(context, i),
        notificationBadge: unread,
      ),
    );
  }
}

/// Shared-axis style page transition — 350ms easeOutCubic.
CustomTransitionPage<T> sharedAxisPage<T>({
  required LocalKey key,
  required Widget child,
}) {
  // motion: 350ms easeOutCubic shared-axis page transition
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: AppMotion.page,
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.pageCurve,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
