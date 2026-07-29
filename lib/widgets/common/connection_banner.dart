import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../services/mqtt_service.dart';
import '../../theme/app_theme.dart';

/// Persistent connection banner — expands/collapses with slide+fade.
class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({
    super.key,
    required this.state,
    this.reconnectSeconds = 0,
    this.onRetry,
    this.collapsed = false,
  });

  final AppMqttState state;
  final int reconnectSeconds;
  final VoidCallback? onRetry;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final (color, label, showRetry) = switch (state) {
      AppMqttState.connecting => (
          AppColors.warning,
          AppStrings.connecting,
          false,
        ),
      AppMqttState.connected => (
          AppColors.secondary,
          AppStrings.connected,
          false,
        ),
      AppMqttState.reconnecting => (
          AppColors.error,
          reconnectSeconds > 0
              ? '${AppStrings.reconnecting} ${reconnectSeconds}s'
              : AppStrings.reconnecting,
          true,
        ),
      AppMqttState.disconnected => (
          AppColors.error,
          AppStrings.disconnected,
          true,
        ),
    };

    // motion: 250ms easeInOutCubic banner slide/fade
    return AnimatedSize(
      duration: AppMotion.banner,
      curve: AppMotion.bannerCurve,
      child: collapsed && state == AppMqttState.connected
          ? const SizedBox.shrink()
          : AnimatedOpacity(
              duration: AppMotion.banner,
              opacity: 1,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenH,
                  vertical: AppSpacing.sm,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    _PulseDot(color: color, pulse: state != AppMqttState.connected),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    if (showRetry && onRetry != null)
                      TextButton(
                        onPressed: onRetry,
                        child: Text(
                          AppStrings.retry,
                          style: TextStyle(color: color),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.color, required this.pulse});

  final Color color;
  final bool pulse;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.pulse) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _PulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulse) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.5 + _c.value * 0.5),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }
}
