import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/sensor_thresholds.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/history_point.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/app_shimmer.dart';
import '../../../widgets/common/state_illustration.dart';
import '../providers/history_provider.dart';
import '../widgets/download_data_sheet.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, this.initialMetric});

  final String? initialMetric;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  bool _searchOpen = false;
  final _searchCtrl = TextEditingController();
  double _drawProgress = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialMetric != null) {
        final m = SensorMetric.values.firstWhere(
          (e) => e.name == widget.initialMetric,
          orElse: () => SensorMetric.temperature,
        );
        ref.read(historyQueryProvider.notifier).state =
            ref.read(historyQueryProvider).copyWith(metric: m);
      }
      // motion: 700ms chart draw-in left-to-right
      setState(() => _drawProgress = 1);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(historyQueryProvider);
    final asyncPoints = ref.watch(historyPointsProvider);
    final chartMetrics = const [
      SensorMetric.temperature,
      SensorMetric.humidity,
      SensorMetric.soilMoisture,
      SensorMetric.ph,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.historyTitle),
        actions: [
          AnimatedContainer(
            // motion: 200ms search expand
            duration: AppMotion.searchExpand,
            width: _searchOpen ? 180 : 48,
            child: _searchOpen
                ? TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: AppStrings.searchDate,
                      isDense: true,
                      border: InputBorder.none,
                    ),
                    onSubmitted: (v) {
                      DateTime? parsed = DateTime.tryParse(v);
                      if (parsed == null) {
                        try {
                          parsed = DateFormat('yyyy-MM-dd').parseStrict(v);
                        } catch (_) {}
                      }
                      if (parsed != null) {
                        ref.read(historyQueryProvider.notifier).state =
                            query.copyWith(jumpTo: parsed);
                        setState(() => _drawProgress = 0);
                        Future.microtask(
                          () => setState(() => _drawProgress = 1),
                        );
                      }
                    },
                  )
                : IconButton(
                    tooltip: AppStrings.searchDate,
                    onPressed: () => setState(() => _searchOpen = true),
                    icon: const Icon(Icons.search_rounded),
                  ),
          ),
          if (_searchOpen)
            IconButton(
              onPressed: () => setState(() => _searchOpen = false),
              icon: const Icon(Icons.close),
            ),
          IconButton(
            tooltip: AppStrings.exportCsv,
            onPressed: () => showDownloadDataSheet(context),
            icon: const Icon(Icons.download_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenH),
        children: [
          _SegmentedMetrics(
            metrics: chartMetrics,
            selected: query.metric,
            onChanged: (m) {
              ref.read(historyQueryProvider.notifier).state =
                  query.copyWith(metric: m, clearJump: true);
              setState(() => _drawProgress = 0);
              Future.microtask(() => setState(() => _drawProgress = 1));
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              for (final r in HistoryRange.values)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(switch (r) {
                      HistoryRange.h24 => AppStrings.range24h,
                      HistoryRange.d7 => AppStrings.range7d,
                      HistoryRange.d30 => AppStrings.range30d,
                    }),
                    selected: query.range == r,
                    onSelected: (_) {
                      ref.read(historyQueryProvider.notifier).state =
                          query.copyWith(range: r);
                      setState(() => _drawProgress = 0);
                      Future.microtask(() => setState(() => _drawProgress = 1));
                    },
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: query.range == r
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: query.range == r
                            ? AppColors.primary
                            : Colors.transparent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          asyncPoints.when(
            loading: () => const ChartSkeleton(),
            error: (_, __) => ErrorStateView(
              onRetry: () => ref.invalidate(historyPointsProvider),
            ),
            data: (points) {
              if (points.isEmpty) {
                return const StateIllustration(
                  icon: Icons.inbox_outlined,
                  title: AppStrings.noReadings,
                  subtitle: AppStrings.changeRangeHint,
                );
              }
              final stats = HistoryStats.from(points);
              return Column(
                children: [
                  SizedBox(
                    height: 240,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: _drawProgress),
                      duration: AppMotion.chartDraw,
                      curve: AppMotion.gaugeCurve,
                      builder: (context, t, _) {
                        final visible = points
                            .take(math.max(2, (points.length * t).round()))
                            .toList();
                        return _HistoryChart(
                          points: visible,
                          color: query.metric.accent,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Row(
                    children: [
                      _StatPill(label: AppStrings.min, value: stats.min),
                      _StatPill(label: AppStrings.max, value: stats.max),
                      _StatPill(label: AppStrings.avg, value: stats.avg),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SegmentedMetrics extends StatelessWidget {
  const _SegmentedMetrics({
    required this.metrics,
    required this.selected,
    required this.onChanged,
  });

  final List<SensorMetric> metrics;
  final SensorMetric selected;
  final ValueChanged<SensorMetric> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: [
          for (final m in metrics)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(m),
                child: AnimatedContainer(
                  duration: AppMotion.navIcon,
                  curve: AppMotion.navCurve,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected == m ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    metricLabel(m.labelKey).split(' ').first,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: selected == m
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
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

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: AppShadows.soft(),
        ),
        child: Column(
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            // motion: 600ms easeOutBack count-up
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: AppMotion.valueChange,
              curve: AppMotion.valueCurve,
              builder: (context, v, _) => Text(
                v.toStringAsFixed(1),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryChart extends StatelessWidget {
  const _HistoryChart({required this.points, required this.color});

  final List<HistoryPoint> points;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final spots = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].value),
    ];
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: math.max(1, points.length - 1).toDouble(),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: math.max(1, (points.length / 4).floorToDouble()),
              getTitlesWidget: (v, _) {
                final i = v.round().clamp(0, points.length - 1);
                return Text(
                  DateFormat.Hm().format(points[i].time),
                  style: Theme.of(context).textTheme.labelSmall,
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: AppColors.textSecondary.withValues(alpha: 0.1),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.surfaceDark,
            getTooltipItems: (touched) => touched
                .map(
                  (t) => LineTooltipItem(
                    '${t.y.toStringAsFixed(1)}\n${DateFormat.MMMd().add_Hm().format(points[t.x.toInt().clamp(0, points.length - 1)].time)}',
                    const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                )
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: 0.35),
                  color.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
