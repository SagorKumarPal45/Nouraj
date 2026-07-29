import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/providers/core_providers.dart';
import '../../../l10n/app_strings.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/animated_toggles.dart';
import '../../../widgets/common/settings_group.dart';
import '../../dashboard/providers/dashboard_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _revealPass = false;

  @override
  Widget build(BuildContext context) {
    final storage = ref.watch(storageServiceProvider);
    final themeMode = ref.watch(themeModeProvider);
    final advanced = storage.mqttAdvanced;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenH),
        children: [
          GroupedSettingsCard(
            title: AppStrings.mqttSettings,
            children: [
              SettingsTile(
                icon: Icons.tune_rounded,
                title: AppStrings.advanced,
                trailing: AnimatedPrefSwitch(
                  value: advanced,
                  label: AppStrings.advanced,
                  onChanged: (v) async {
                    await storage.setMqttAdvanced(v);
                    setState(() {});
                  },
                ),
              ),
              _ReadonlyField(
                label: AppStrings.broker,
                value: AppConfig.mqttHost,
                editable: advanced,
              ),
              _ReadonlyField(
                label: AppStrings.port,
                value: '${AppConfig.mqttPort}',
                editable: advanced,
              ),
              _ReadonlyField(
                label: AppStrings.topic,
                value: AppConfig.mqttTopic,
                editable: advanced,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: TextField(
                  readOnly: !advanced,
                  obscureText: !_revealPass,
                  controller: TextEditingController(
                    text: storage.mqttPassword ?? AppConfig.mqttPassword,
                  ),
                  onChanged: advanced
                      ? (v) {
                          storage.setMqttCredentials(
                            storage.mqttUsername ?? AppConfig.mqttUsername,
                            v,
                          );
                        }
                      : null,
                  decoration: InputDecoration(
                    labelText: AppStrings.password,
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _revealPass = !_revealPass),
                      icon: Icon(
                        _revealPass
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          GroupedSettingsCard(
            title: AppStrings.theme,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _ThemeSegmented(
                  mode: themeMode,
                  onChanged: (m) =>
                      ref.read(themeModeProvider.notifier).setMode(m),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          GroupedSettingsCard(
            title: AppStrings.notifPrefs,
            children: [
              SettingsTile(
                icon: Icons.water_rounded,
                title: AppStrings.prefPump,
                trailing: AnimatedPrefSwitch(
                  value: storage.prefPump,
                  label: AppStrings.prefPump,
                  onChanged: (v) async {
                    await storage.setPrefPump(v);
                    setState(() {});
                  },
                ),
              ),
              SettingsTile(
                icon: Icons.water_drop_outlined,
                title: AppStrings.prefRain,
                trailing: AnimatedPrefSwitch(
                  value: storage.prefRain,
                  label: AppStrings.prefRain,
                  onChanged: (v) async {
                    await storage.setPrefRain(v);
                    setState(() {});
                  },
                ),
              ),
              SettingsTile(
                icon: Icons.thermostat,
                title: AppStrings.prefTemp,
                trailing: AnimatedPrefSwitch(
                  value: storage.prefTemp,
                  label: AppStrings.prefTemp,
                  onChanged: (v) async {
                    await storage.setPrefTemp(v);
                    setState(() {});
                  },
                ),
              ),
              SettingsTile(
                icon: Icons.grass,
                title: AppStrings.prefMoisture,
                trailing: AnimatedPrefSwitch(
                  value: storage.prefMoisture,
                  label: AppStrings.prefMoisture,
                  onChanged: (v) async {
                    await storage.setPrefMoisture(v);
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _ReadonlyField extends StatelessWidget {
  const _ReadonlyField({
    required this.label,
    required this.value,
    required this.editable,
  });

  final String label;
  final String value;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        readOnly: !editable,
        controller: TextEditingController(text: value),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

class _ThemeSegmented extends StatelessWidget {
  const _ThemeSegmented({required this.mode, required this.onChanged});

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      (ThemeMode.light, AppStrings.themeLight),
      (ThemeMode.dark, AppStrings.themeDark),
      (ThemeMode.system, AppStrings.themeSystem),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(item.$1),
                child: AnimatedContainer(
                  duration: AppMotion.navIcon,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: mode == item.$1
                        ? AppColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    item.$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: mode == item.$1
                          ? Colors.white
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
