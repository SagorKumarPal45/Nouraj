import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/providers/auth_provider.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/devices/screens/devices_screen.dart';
import '../features/disease/screens/disease_scan_screen.dart';
import '../features/history/screens/history_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/splash/splash_screen.dart';
import 'app_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: _AuthRefresh(ref),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final loggingIn = loc == '/login';
      final splashing = loc == '/splash';
      final onboarding = loc == '/onboarding';

      if (auth.status == AuthStatus.unknown || splashing) return null;

      if (auth.status == AuthStatus.unauthenticated) {
        if (loggingIn || onboarding) return null;
        return '/login';
      }

      if (loggingIn) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (c, s) =>
            sharedAxisPage(key: s.pageKey, child: const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (c, s) =>
            sharedAxisPage(key: s.pageKey, child: const OnboardingScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (c, s) =>
            sharedAxisPage(key: s.pageKey, child: const LoginScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                pageBuilder: (c, s) => sharedAxisPage(
                  key: s.pageKey,
                  child: const DashboardScreen(),
                ),
                routes: [
                  // Scan Leaf lives inside the shell so bottom nav stays visible.
                  GoRoute(
                    path: 'scan',
                    pageBuilder: (c, s) => sharedAxisPage(
                      key: s.pageKey,
                      child: const DiseaseScanScreen(),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                pageBuilder: (c, s) => sharedAxisPage(
                  key: s.pageKey,
                  child: HistoryScreen(
                    initialMetric: s.uri.queryParameters['metric'],
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/devices',
                pageBuilder: (c, s) => sharedAxisPage(
                  key: s.pageKey,
                  child: const DevicesScreen(),
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    pageBuilder: (c, s) => sharedAxisPage(
                      key: s.pageKey,
                      child: DeviceDetailScreen(
                        deviceId: s.pathParameters['id']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                pageBuilder: (c, s) => sharedAxisPage(
                  key: s.pageKey,
                  child: const NotificationsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                pageBuilder: (c, s) => sharedAxisPage(
                  key: s.pageKey,
                  child: const ProfileScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootKey,
        pageBuilder: (c, s) =>
            sharedAxisPage(key: s.pageKey, child: const SettingsScreen()),
      ),
      // Old deep link → shell scan (keeps bottom nav).
      GoRoute(
        path: '/disease-scan',
        redirect: (_, __) => '/home/scan',
      ),
    ],
  );
});

class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(this._ref) {
    _ref.listen(authProvider, (_, __) => notifyListeners());
  }
  final Ref _ref;
}
