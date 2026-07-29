import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../l10n/app_strings.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/gradient_button.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;

  static const _slides = [
    (
      Icons.sensors_rounded,
      AppStrings.onboard1Title,
      AppStrings.onboard1Body,
    ),
    (
      Icons.notifications_active_rounded,
      AppStrings.onboard2Title,
      AppStrings.onboard2Body,
    ),
    (
      Icons.insights_rounded,
      AppStrings.onboard3Title,
      AppStrings.onboard3Body,
    ),
  ];

  Future<void> _finish() async {
    await ref.read(storageServiceProvider).setOnboarded(true);
    if (mounted) context.go('/login');
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _finish,
                child: Text(AppStrings.skip),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _page,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxxl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppGradients.heroGradient,
                            boxShadow: AppShadows.soft(),
                          ),
                          child: Icon(s.$1, size: 88, color: Colors.white),
                        ),
                        const SizedBox(height: AppSpacing.xxxl),
                        Text(
                          s.$2,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          s.$3,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = i == _index;
                // motion: active dot elongates to pill
                return AnimatedContainer(
                  duration: AppMotion.navIcon,
                  curve: AppMotion.navCurve,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 28 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary
                        : AppColors.primary.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                0,
                AppSpacing.screenH,
                AppSpacing.xxl,
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.banner,
                child: last
                    ? GradientButton(
                        key: const ValueKey('start'),
                        label: AppStrings.getStarted,
                        onPressed: _finish,
                      )
                    : Align(
                        key: const ValueKey('next'),
                        alignment: Alignment.centerRight,
                        child: PressableScale(
                          onTap: () => _page.nextPage(
                            duration: AppMotion.page,
                            curve: AppMotion.pageCurve,
                          ),
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppGradients.buttonGradient,
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
