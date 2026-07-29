import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Brand leaf spinner for pull-to-refresh.
class LeafRefreshIndicator extends StatelessWidget {
  const LeafRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.primary,
      backgroundColor: Theme.of(context).cardColor,
      displacement: 48,
      child: child,
    );
  }
}
