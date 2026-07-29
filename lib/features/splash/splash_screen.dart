import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../l10n/app_strings.dart';
import '../../../theme/app_theme.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _logo;
  late final Animation<double> _scale;
  late final Animation<double> _fade;
  bool _authReady = false;
  bool _minTimeDone = false;

  @override
  void initState() {
    super.initState();
    // motion: 800ms logo scale+fade on splash
    _logo = AnimationController(vsync: this, duration: AppMotion.splashLogo);
    _scale = CurvedAnimation(parent: _logo, curve: Curves.easeOutBack);
    _fade = CurvedAnimation(parent: _logo, curve: Curves.easeOut);
    _logo.forward();
    _boot();
  }

  Future<void> _boot() async {
    await Future.wait([
      Future<void>.delayed(AppMotion.splashHold).then((_) {
        _minTimeDone = true;
      }),
      Future<void>.delayed(Duration.zero).then((_) async {
        // Wait for auth bootstrap
        await Future<void>.delayed(const Duration(milliseconds: 400));
        _authReady = true;
      }),
    ]);
    _navigateWhenReady();
  }

  void _navigateWhenReady() {
    if (!mounted || !_authReady || !_minTimeDone) {
      if (mounted && _authReady && !_minTimeDone) {
        Future.delayed(const Duration(milliseconds: 100), _navigateWhenReady);
      } else if (mounted && !_authReady && _minTimeDone) {
        Future.delayed(const Duration(milliseconds: 100), _navigateWhenReady);
      }
      return;
    }
    final onboarded = ref.read(storageServiceProvider).onboarded;
    final auth = ref.read(authProvider);
    if (!onboarded) {
      context.go('/onboarding');
    } else if (auth.status == AuthStatus.authenticated) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _logo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Re-check when auth resolves
    ref.listen(authProvider, (_, next) {
      if (next.status != AuthStatus.unknown) {
        _authReady = true;
        _navigateWhenReady();
      }
    });

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppGradients.heroGradient),
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: Tween(begin: 0.85, end: 1.0).animate(_scale),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 112,
                  height: 112,
                  filterQuality: FilterQuality.high,
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  AppStrings.appName,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // Tagline delayed ~100ms after name via Tween stagger feel
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOut,
                  builder: (context, t, child) => Opacity(
                    opacity: t.clamp(0, 1),
                    child: child,
                  ),
                  child: Text(
                    AppStrings.tagline,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
