import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/device_info.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/leaf_refresh.dart';
import '../../../widgets/common/state_illustration.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../providers/devices_provider.dart';

class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(devicesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.devicesTitle)),
      body: LeafRefreshIndicator(
        onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
        child: devices.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 80),
                  StateIllustration(
                    icon: Icons.devices_other_outlined,
                    title: AppStrings.noDevices,
                    subtitle: AppStrings.addFirstDevice,
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.screenH),
                itemCount: devices.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, i) {
                  final d = devices[i];
                  return _DeviceCard(
                    device: d,
                    onTap: () => context.push('/devices/${d.id}'),
                  );
                },
              ),
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.device, required this.onTap});

  final DeviceInfo device;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.cardLg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: AppShadows.soft(),
          ),
          child: Row(
            children: [
              _StatusRing(online: device.online),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(device.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      '${device.id} · ${device.project}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _MqttChip(online: device.online),
                        const SizedBox(width: 8),
                        Text(
                          '${AppStrings.lastOnline} ${relativeTime(device.lastOnline)}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _SignalBars(bars: device.signalBars),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusRing extends StatefulWidget {
  const _StatusRing({required this.online});
  final bool online;

  @override
  State<_StatusRing> createState() => _StatusRingState();
}

class _StatusRingState extends State<_StatusRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.online) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _StatusRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.online) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.online ? AppColors.online : AppColors.offline;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: color.withValues(
                alpha: widget.online ? 0.4 + _c.value * 0.6 : 0.5,
              ),
              width: 3,
            ),
          ),
          child: Icon(Icons.memory_rounded, color: color),
        );
      },
    );
  }
}

class _MqttChip extends StatelessWidget {
  const _MqttChip({required this.online});
  final bool online;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: (online ? AppColors.online : AppColors.offline)
            .withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        online ? AppStrings.online : AppStrings.offline,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: online ? AppColors.online : AppColors.offline,
            ),
      ),
    );
  }
}

class _SignalBars extends StatelessWidget {
  const _SignalBars({required this.bars});
  final int bars;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(4, (i) {
        final on = i < bars;
        return Container(
          width: 4,
          height: 6.0 + i * 4,
          margin: const EdgeInsets.only(left: 2),
          decoration: BoxDecoration(
            color: on
                ? AppColors.primary
                : AppColors.textSecondary.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

class DeviceDetailScreen extends ConsumerWidget {
  const DeviceDetailScreen({super.key, required this.deviceId});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = ref.watch(devicesProvider).firstWhere(
          (d) => d.id == deviceId,
          orElse: () => DeviceInfo(
            id: deviceId,
            name: 'Unknown',
            project: '—',
            online: false,
            lastOnline: DateTime.now(),
          ),
        );

    final jsonPretty = const JsonEncoder.withIndent('  ')
        .convert(device.lastPayload ?? {'status': 'no payload yet'});

    return Scaffold(
      appBar: AppBar(title: Text(device.name)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenH),
        children: [
          Center(child: _StatusRing(online: device.online)),
          const SizedBox(height: AppSpacing.lg),
          Text(device.id, textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge),
          Text(device.project,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xxl),
          _InfoRow(label: AppStrings.firmware, value: device.firmware),
          _InfoRow(
            label: AppStrings.battery,
            value: '${device.batteryPercent}%',
            trailing: Icon(
              device.batteryPercent > 20
                  ? Icons.battery_charging_full
                  : Icons.battery_alert,
              color: device.batteryPercent > 20
                  ? AppColors.secondary
                  : AppColors.error,
            ),
          ),
          _InfoRow(
            label: AppStrings.lastOnline,
            value: relativeTime(device.lastOnline),
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton.icon(
            onPressed: () => ref.read(dashboardProvider.notifier).retry(),
            icon: const Icon(Icons.sync_rounded),
            label: const Text(AppStrings.reconnect),
          ),
          const SizedBox(height: AppSpacing.xxl),
          ExpansionTile(
            title: const Text(AppStrings.rawPayload),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.backgroundDark,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
                child: Text(
                  jsonPretty,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: Color(0xFF81C784),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.trailing});

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}
