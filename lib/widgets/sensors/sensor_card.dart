import 'package:flutter/material.dart';

import '../../core/constants/sensor_thresholds.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../common/status_chip.dart';
import 'sensor_visuals.dart';

class SensorCard extends StatefulWidget {
  const SensorCard({
    super.key,
    required this.metric,
    required this.value,
    required this.status,
    required this.gradient,
    this.sparkline = const [],
    this.updatedAt,
    this.boolValue,
    this.onTap,
    this.index = 0,
  });

  final SensorMetric metric;
  final double value;
  final SensorStatus status;
  final Gradient gradient;
  final List<double> sparkline;
  final DateTime? updatedAt;
  final bool? boolValue;
  final VoidCallback? onTap;
  final int index;

  @override
  State<SensorCard> createState() => _SensorCardState();
}

class _SensorCardState extends State<SensorCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow;
  double _displayFrom = 0;

  @override
  void initState() {
    super.initState();
    _displayFrom = widget.value;
    _glow = AnimationController(vsync: this, duration: AppMotion.glowPulse);
  }

  @override
  void didUpdateWidget(covariant SensorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value ||
        oldWidget.boolValue != widget.boolValue) {
      _displayFrom = oldWidget.value;
      // motion: 500ms glow pulse once per MQTT update — obvious, not looping
      _glow.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // motion: 300ms easeOutQuint + 40ms stagger card entrance
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.cardEntrance + AppMotion.cardStagger * widget.index,
      curve: AppMotion.cardCurve,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - t)),
            child: child,
          ),
        );
      },
      child: AnimatedBuilder(
        animation: _glow,
        builder: (context, child) {
          final glowT = Curves.easeInOut.transform(
            _glow.value < 0.5 ? _glow.value * 2 : (1 - _glow.value) * 2,
          );
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              boxShadow: [
                ...AppShadows.soft(color: widget.metric.accent),
                if (glowT > 0)
                  BoxShadow(
                    color: widget.metric.accent.withValues(alpha: 0.55 * glowT),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
              ],
            ),
            child: child,
          );
        },
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: Ink(
              decoration: BoxDecoration(
                gradient: widget.gradient,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.cardLg),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  color: (isDark ? Colors.black : Colors.white)
                      .withValues(alpha: isDark ? 0.25 : 0.18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.metric.icon,
                            size: 20,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        StatusChip(status: widget.status),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _ValueRow(
                      metric: widget.metric,
                      from: _displayFrom,
                      to: widget.value,
                      boolValue: widget.boolValue,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MetricVisual(
                      metric: widget.metric,
                      value: widget.value,
                      boolValue: widget.boolValue,
                    ),
                    const Spacer(),
                    MiniSparkline(
                      values: widget.sparkline,
                      color: widget.metric.accent.withValues(alpha: 0.9),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      widget.updatedAt == null
                          ? '—'
                          : AppStrings.updatedAgo.replaceFirst(
                              '{s}',
                              relativeTime(widget.updatedAt!),
                            ),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.metric,
    required this.from,
    required this.to,
    this.boolValue,
  });

  final SensorMetric metric;
  final double from;
  final double to;
  final bool? boolValue;

  @override
  Widget build(BuildContext context) {
    if (metric == SensorMetric.rain) {
      return Text(
        (boolValue ?? false) ? AppStrings.raining : AppStrings.dry,
        style: AppTypography.numericDisplay(color: Colors.white).copyWith(
          fontSize: 28,
        ),
      );
    }
    if (metric == SensorMetric.pump) {
      return Text(
        (boolValue ?? false) ? AppStrings.pumpOn : AppStrings.pumpOff,
        style: AppTypography.numericDisplay(color: Colors.white).copyWith(
          fontSize: 28,
        ),
      );
    }

    // motion: 600ms easeOutBack number tween per design system
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from, end: to),
      duration: AppMotion.valueChange,
      curve: AppMotion.valueCurve,
      builder: (context, v, _) {
        final text = metric == SensorMetric.ph
            ? v.toStringAsFixed(1)
            : v.toStringAsFixed(1);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              text,
              style: AppTypography.numericDisplay(color: Colors.white),
            ),
            const SizedBox(width: 4),
            Text(
              metric.unit,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
            ),
          ],
        );
      },
    );
  }
}

class _MetricVisual extends StatelessWidget {
  const _MetricVisual({
    required this.metric,
    required this.value,
    this.boolValue,
  });

  final SensorMetric metric;
  final double value;
  final bool? boolValue;

  @override
  Widget build(BuildContext context) {
    return switch (metric) {
      SensorMetric.temperature => TempGaugeArc(value: value),
      SensorMetric.humidity =>
        LiquidProgressBar(value: value, color: AppColors.humidity),
      SensorMetric.soilMoisture =>
        LiquidProgressBar(value: value, color: AppColors.soil),
      SensorMetric.rain => RainVisual(raining: boolValue ?? false),
      SensorMetric.pump => Tooltip(
          message: AppStrings.autoMode,
          child: PumpVisual(on: boolValue ?? false),
        ),
      SensorMetric.ph => PhScaleBar(value: value),
    };
  }
}
