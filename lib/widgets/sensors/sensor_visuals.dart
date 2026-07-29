import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class TempGaugeArc extends StatelessWidget {
  const TempGaugeArc({super.key, required this.value, this.max = 50});

  final double value;
  final double max;

  @override
  Widget build(BuildContext context) {
    // motion: 800ms easeInOutCubic gauge fill per design system
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: (value / max).clamp(0.0, 1.0)),
      duration: AppMotion.gaugeFill,
      curve: AppMotion.gaugeCurve,
      builder: (context, t, _) {
        return CustomPaint(
          size: const Size(72, 40),
          painter: _ArcPainter(progress: t, color: AppColors.temp),
        );
      },
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(4, 8, size.width - 8, size.height * 1.6);
    final bg = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, bg);
    canvas.drawArc(rect, math.pi, math.pi * progress, false, fg);
  }

  @override
  bool shouldRepaint(covariant _ArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class LiquidProgressBar extends StatelessWidget {
  const LiquidProgressBar({
    super.key,
    required this.value,
    required this.color,
  });

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // motion: 800ms easeInOutCubic progress fill
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: (value / 100).clamp(0.0, 1.0)),
      duration: AppMotion.gaugeFill,
      curve: AppMotion.gaugeCurve,
      builder: (context, t, _) {
        return Container(
          height: 10,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            color: color.withValues(alpha: 0.18),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: t,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0.7), color],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class PhScaleBar extends StatelessWidget {
  const PhScaleBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: LayoutBuilder(
        builder: (context, c) {
          // motion: 600ms easeOutBack marker position
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: (value / 14).clamp(0.0, 1.0)),
            duration: AppMotion.valueChange,
            curve: AppMotion.valueCurve,
            builder: (context, t, _) {
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFE57373),
                          Color(0xFFFFF176),
                          Color(0xFF81C784),
                          Color(0xFF64B5F6),
                          Color(0xFFBA68C8),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: (c.maxWidth - 14) * t,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.ph, width: 2),
                        boxShadow: AppShadows.soft(color: AppColors.ph),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class MiniSparkline extends StatelessWidget {
  const MiniSparkline({
    super.key,
    required this.values,
    required this.color,
  });

  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) {
      return const SizedBox(height: 30);
    }
    final spots = [
      for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
    ];
    return SizedBox(
      height: 30,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (values.length - 1).toDouble(),
          minY: values.reduce(math.min) - 0.5,
          maxY: values.reduce(math.max) + 0.5,
          titlesData: const FlTitlesData(show: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: color,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: color.withValues(alpha: 0.15),
              ),
            ),
          ],
        ),
        duration: Duration.zero,
      ),
    );
  }
}

class RainVisual extends StatefulWidget {
  const RainVisual({super.key, required this.raining});

  final bool raining;

  @override
  State<RainVisual> createState() => _RainVisualState();
}

class _RainVisualState extends State<RainVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ripple;

  @override
  void initState() {
    super.initState();
    _ripple = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.raining) _ripple.repeat();
  }

  @override
  void didUpdateWidget(covariant RainVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.raining) {
      if (!_ripple.isAnimating) _ripple.repeat();
    } else {
      _ripple.stop();
      _ripple.value = 0;
    }
  }

  @override
  void dispose() {
    _ripple.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: AnimatedSwitcher(
        duration: AppMotion.banner,
        child: widget.raining
            ? AnimatedBuilder(
                key: const ValueKey('rain'),
                animation: _ripple,
                builder: (context, _) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final s in [0.0, 0.35, 0.7])
                        Opacity(
                          opacity: (1 - ((_ripple.value + s) % 1.0)) * 0.45,
                          child: Container(
                            width: 20 + 28 * ((_ripple.value + s) % 1.0),
                            height: 20 + 28 * ((_ripple.value + s) % 1.0),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.rain,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      const Icon(Icons.water_drop, color: AppColors.rain, size: 22),
                    ],
                  );
                },
              )
            : const Icon(
                Icons.wb_sunny_rounded,
                key: ValueKey('sun'),
                color: AppColors.warning,
                size: 28,
              ),
      ),
    );
  }
}

class PumpVisual extends StatefulWidget {
  const PumpVisual({super.key, required this.on});

  final bool on;

  @override
  State<PumpVisual> createState() => _PumpVisualState();
}

class _PumpVisualState extends State<PumpVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.on) _spin.repeat();
  }

  @override
  void didUpdateWidget(covariant PumpVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.on) {
      if (!_spin.isAnimating) _spin.repeat();
    } else {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.on)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: AppShadows.glow(AppColors.pump),
              ),
            ),
          RotationTransition(
            turns: _spin,
            child: Icon(
              Icons.settings,
              color: widget.on ? AppColors.pump : AppColors.offline,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}
