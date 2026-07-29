import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_strings.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/animated_toggles.dart';
import '../../../widgets/common/settings_group.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenH),
        children: [
          Center(
            child: Column(
              children: [
                Hero(
                  tag: 'profile-avatar',
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      (user?.firstName.isNotEmpty ?? false)
                          ? user!.firstName[0].toUpperCase()
                          : 'N',
                      style: const TextStyle(
                        fontSize: 36,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  user?.fullName ?? 'Farmer',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  user?.email ?? '',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          GroupedSettingsCard(
            title: AppStrings.account,
            children: [
              SettingsTile(
                icon: Icons.eco_outlined,
                title: AppStrings.diseaseScanTitle,
                subtitle: 'AgriVision AI',
                onTap: () => context.go('/home/scan'),
              ),
              SettingsTile(
                icon: Icons.settings_outlined,
                title: AppStrings.settingsTitle,
                onTap: () => context.push('/settings'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          GroupedSettingsCard(
            title: AppStrings.preferences,
            children: [
              SettingsTile(
                icon: Icons.dark_mode_outlined,
                title: AppStrings.darkMode,
                trailing: ThemeMorphSwitch(
                  value: isDark,
                  onChanged: (v) {
                    ref.read(themeModeProvider.notifier).setMode(
                          v ? ThemeMode.dark : ThemeMode.light,
                        );
                  },
                ),
              ),
              SettingsTile(
                icon: Icons.language_rounded,
                title: AppStrings.language,
                subtitle: AppStrings.english,
                onTap: () => _showLanguageSheet(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          GroupedSettingsCard(
            title: AppStrings.about,
            children: [
              SettingsTile(
                icon: Icons.info_outline,
                title: AppStrings.version,
                subtitle: '1.0.0',
                trailing: const SizedBox.shrink(),
              ),
              SettingsTile(
                icon: Icons.article_outlined,
                title: AppStrings.licenses,
                onTap: () => showLicensePage(context: context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          GroupedSettingsCard(
            title: '',
            children: [
              SettingsTile(
                icon: Icons.logout_rounded,
                title: AppStrings.logout,
                iconColor: AppColors.error,
                titleColor: AppColors.error,
                trailing: const SizedBox.shrink(),
                onTap: () => _confirmLogout(context, ref),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxxl),
          const Center(child: _AppCreatorMark()),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  void _showLanguageSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.language,
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            ListTile(
              leading: const Text('🇬🇧', style: TextStyle(fontSize: 24)),
              title: const Text(AppStrings.english),
              trailing: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: AppMotion.navIcon,
                builder: (context, t, child) => Opacity(opacity: t, child: child),
                child: const Icon(Icons.check_circle, color: AppColors.primary),
              ),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'logout',
      pageBuilder: (ctx, a1, a2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Center(
            child: Container(
              margin: const EdgeInsets.all(AppSpacing.xxxl),
              padding: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(
                color: Theme.of(ctx).cardColor.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(AppRadius.sheet),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.logoutConfirm,
                    style: Theme.of(ctx).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text(AppStrings.cancel),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.error,
                          ),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text(AppStrings.logout),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (ok == true) {
      await ref.read(authProvider.notifier).logout();
      if (context.mounted) context.go('/login');
    }
  }
}

/// Quiet credit mark at the bottom of Profile — "App creator SP" in a circle.
class _AppCreatorMark extends StatelessWidget {
  const _AppCreatorMark();

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.textSecondary.withValues(alpha: 0.45);
    return Opacity(
      opacity: 0.72,
      child: Container(
        width: 88,
        height: 88,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: muted, width: 1),
        ),
        child: Text.rich(
          TextSpan(
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: muted,
                  height: 1.25,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
            children: const [
              TextSpan(text: 'App creator\n'),
              TextSpan(
                text: 'SP',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
