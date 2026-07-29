import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/sensor_thresholds.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_strings.dart';
import '../../../services/mqtt_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/app_shimmer.dart';
import '../../../widgets/common/gradient_button.dart';
import '../../../widgets/common/leaf_refresh.dart';
import '../../../widgets/common/state_illustration.dart';
import '../../../widgets/sensors/sensor_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../history/widgets/download_data_sheet.dart';
import '../../notifications/providers/notifications_provider.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late final Timer _clock;
  DateTime _now = DateTime.now();
  bool _fabOpen = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dash = ref.watch(dashboardProvider);
    final user = ref.watch(authProvider).user;
    final unread = ref.watch(unreadCountProvider);

    return Scaffold(
      floatingActionButton: _QuickFab(
        open: _fabOpen,
        onToggle: () => setState(() => _fabOpen = !_fabOpen),
        onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
        onExport: () => showDownloadDataSheet(context),
        onAdd: () => context.go('/devices'),
        onScanLeaf: () {
          setState(() => _fabOpen = false);
          context.go('/home/scan');
        },
      ),
      body: LeafRefreshIndicator(
        onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _DashboardHeader(
                greeting: greetingFor(_now),
                name: user?.firstName ?? 'Farmer',
                clock: formatClock(_now),
                unread: unread > 0,
                mqttConnected: dash.mqttState == AppMqttState.connected,
                onProfile: () => context.go('/profile'),
                onNotifications: () => context.go('/notifications'),
              ),
            ),
            if (dash.loading)
              const SliverToBoxAdapter(child: SensorGridSkeleton())
            else if (dash.error != null)
              SliverFillRemaining(
                child: ErrorStateView(
                  message: dash.error,
                  onRetry: () => ref.read(dashboardProvider.notifier).retry(),
                ),
              )
            else if (dash.reading == null)
              const SliverFillRemaining(
                child: StateIllustration(
                  icon: Icons.grass_rounded,
                  title: AppStrings.empty,
                  subtitle: 'Waiting for the first sensor packet…',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  AppSpacing.sm,
                  AppSpacing.screenH,
                  120,
                ),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final reading = dash.reading!;
                    final cards = <Widget>[
                      SensorCard(
                        index: 0,
                        metric: SensorMetric.temperature,
                        value: reading.temp,
                        status: reading.statusFor(SensorMetric.temperature),
                        gradient: AppGradients.cardGradientTemp,
                        sparkline: dash.sparkline['temp'] ?? [],
                        updatedAt: reading.timestamp,
                        onTap: () => context.go('/history?metric=temperature'),
                      ),
                      SensorCard(
                        index: 1,
                        metric: SensorMetric.humidity,
                        value: reading.hum,
                        status: reading.statusFor(SensorMetric.humidity),
                        gradient: AppGradients.cardGradientHumidity,
                        sparkline: dash.sparkline['hum'] ?? [],
                        updatedAt: reading.timestamp,
                        onTap: () => context.go('/history?metric=humidity'),
                      ),
                      SensorCard(
                        index: 2,
                        metric: SensorMetric.soilMoisture,
                        value: reading.soilMoisture,
                        status: reading.statusFor(SensorMetric.soilMoisture),
                        gradient: AppGradients.cardGradientSoil,
                        sparkline: dash.sparkline['soil'] ?? [],
                        updatedAt: reading.timestamp,
                        onTap: () => context.go('/history?metric=soilMoisture'),
                      ),
                      SensorCard(
                        index: 3,
                        metric: SensorMetric.rain,
                        value: reading.rain ? 1 : 0,
                        boolValue: reading.rain,
                        status: reading.statusFor(SensorMetric.rain),
                        gradient: AppGradients.cardGradientRain,
                        sparkline: dash.sparkline['rain'] ?? [],
                        updatedAt: reading.timestamp,
                        onTap: () => context.go('/history?metric=rain'),
                      ),
                      SensorCard(
                        index: 4,
                        metric: SensorMetric.pump,
                        value: reading.pumpStat ? 1 : 0,
                        boolValue: reading.pumpStat,
                        status: reading.statusFor(SensorMetric.pump),
                        gradient: AppGradients.cardGradientPump,
                        sparkline: dash.sparkline['pump'] ?? [],
                        updatedAt: reading.timestamp,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text(AppStrings.autoMode)),
                          );
                        },
                      ),
                      SensorCard(
                        index: 5,
                        metric: SensorMetric.ph,
                        value: reading.ph,
                        status: reading.statusFor(SensorMetric.ph),
                        gradient: AppGradients.cardGradientPh,
                        sparkline: dash.sparkline['ph'] ?? [],
                        updatedAt: reading.timestamp,
                        onTap: () => context.go('/history?metric=ph'),
                      ),
                    ];

                    return SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        mainAxisExtent: 230,
                        crossAxisSpacing: AppSpacing.gutter,
                        mainAxisSpacing: AppSpacing.gutter,
                      ),
                      delegate: SliverChildListDelegate(cards),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.greeting,
    required this.name,
    required this.clock,
    required this.unread,
    required this.mqttConnected,
    required this.onProfile,
    required this.onNotifications,
  });

  final String greeting;
  final String name;
  final String clock;
  final bool unread;
  final bool mqttConnected;
  final VoidCallback onProfile;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 120,
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + AppSpacing.sm,
        left: AppSpacing.screenH,
        right: AppSpacing.screenH,
        bottom: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        gradient: AppGradients.headerFade(isDark),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.sheet),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(greeting, style: Theme.of(context).textTheme.bodyMedium),
                Text(
                  name,
                  style: Theme.of(context).textTheme.headlineMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  if (mqttConnected)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: const BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  Text(clock, style: AppTypography.monoClock()),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.wb_cloudy_outlined, size: 18),
                  const SizedBox(width: 4),
                  Text('28°', style: Theme.of(context).textTheme.labelSmall),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: 'Notifications',
                    child: IconButton(
                      onPressed: onNotifications,
                      icon: Badge(
                        isLabelVisible: unread,
                        smallSize: 8,
                        child: const Icon(Icons.notifications_outlined),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Profile',
                    child: GestureDetector(
                      onTap: onProfile,
                      child: Hero(
                        tag: 'profile-avatar',
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'N',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickFab extends StatelessWidget {
  const _QuickFab({
    required this.open,
    required this.onToggle,
    required this.onRefresh,
    required this.onExport,
    required this.onAdd,
    required this.onScanLeaf,
  });

  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onRefresh;
  final VoidCallback onExport;
  final VoidCallback onAdd;
  final VoidCallback onScanLeaf;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // motion: 250ms staggered FAB menu
        if (open) ...[
          _FabAction(
            delay: 0,
            icon: Icons.eco_rounded,
            label: AppStrings.diseaseScanFab,
            onTap: onScanLeaf,
          ),
          _FabAction(
            delay: 40,
            icon: Icons.refresh_rounded,
            label: AppStrings.refresh,
            onTap: onRefresh,
          ),
          _FabAction(
            delay: 80,
            icon: Icons.file_download_outlined,
            label: AppStrings.exportCsv,
            onTap: onExport,
          ),
          _FabAction(
            delay: 120,
            icon: Icons.add_rounded,
            label: AppStrings.addDevice,
            onTap: onAdd,
          ),
          const SizedBox(height: 8),
        ],
        PressableScale(
          onTap: onToggle,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.buttonGradient,
              boxShadow: AppShadows.soft(),
            ),
            child: AnimatedRotation(
              turns: open ? 0.125 : 0,
              duration: AppMotion.fabMenu,
              child: Icon(
                open ? Icons.close : Icons.bolt_rounded,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FabAction extends StatelessWidget {
  const _FabAction({
    required this.delay,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final int delay;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.fabMenu + Duration(milliseconds: delay),
      curve: AppMotion.cardCurve,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - t)),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text(label, style: Theme.of(context).textTheme.labelSmall),
              ),
            ),
            const SizedBox(width: 8),
            FloatingActionButton.small(
              heroTag: label,
              onPressed: onTap,
              backgroundColor: AppColors.primary,
              child: Icon(icon, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
