import 'package:flutter/material.dart';

import '../../core/constants/sensor_thresholds.dart';
import '../../core/utils/formatters.dart';
import '../../theme/app_theme.dart';

class StatusChip extends StatefulWidget {
  const StatusChip({super.key, required this.status});

  final SensorStatus status;

  @override
  State<StatusChip> createState() => _StatusChipState();
}

class _StatusChipState extends State<StatusChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    // motion: critical chip subtle pulse loop
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.status == SensorStatus.critical) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant StatusChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == SensorStatus.critical) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.status.color;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final glow = widget.status == SensorStatus.critical
            ? 0.25 + _pulse.value * 0.35
            : 0.18;
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: glow),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Text(
            metricLabel(widget.status.labelKey),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        );
      },
    );
  }
}
