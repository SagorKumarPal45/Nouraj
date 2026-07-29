import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/sensor_thresholds.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/app_notification.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/state_illustration.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadCountProvider);
    final grouped = _group(items);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.notificationsTitle),
        actions: [
          TextButton(
            onPressed: unread == 0
                ? null
                : () => ref.read(notificationsProvider.notifier).markAllRead(),
            child: Text(
              AppStrings.markAllRead,
              style: TextStyle(
                color: unread == 0
                    ? AppColors.textSecondary.withValues(alpha: 0.4)
                    : AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? const StateIllustration(
              icon: Icons.notifications_none_rounded,
              title: AppStrings.allCaughtUp,
              subtitle: AppStrings.noNotifications,
            )
          : CustomScrollView(
              slivers: [
                for (final entry in grouped.entries) ...[
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SectionHeader(entry.key),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final n = entry.value[i];
                        return _NotifCard(
                          notification: n,
                          onTap: () => ref
                              .read(notificationsProvider.notifier)
                              .markRead(n.id),
                          onDismiss: () => ref
                              .read(notificationsProvider.notifier)
                              .dismiss(n.id),
                        );
                      },
                      childCount: entry.value.length,
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
    );
  }

  Map<String, List<AppNotification>> _group(List<AppNotification> items) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final map = <String, List<AppNotification>>{
      AppStrings.today: [],
      AppStrings.yesterday: [],
      AppStrings.earlier: [],
    };
    for (final n in items) {
      final d = DateTime(n.createdAt.year, n.createdAt.month, n.createdAt.day);
      if (d == today) {
        map[AppStrings.today]!.add(n);
      } else if (d == yesterday) {
        map[AppStrings.yesterday]!.add(n);
      } else {
        map[AppStrings.earlier]!.add(n);
      }
    }
    map.removeWhere((_, v) => v.isEmpty);
    return map;
  }
}

class _SectionHeader extends SliverPersistentHeaderDelegate {
  _SectionHeader(this.title);
  final String title;

  @override
  double get minExtent => 36;
  @override
  double get maxExtent => 36;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  @override
  bool shouldRebuild(covariant _SectionHeader oldDelegate) =>
      oldDelegate.title != title;
}

class _NotifCard extends StatelessWidget {
  const _NotifCard({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  Color get _accent => switch (notification.severity) {
        NotifSeverity.info => AppColors.info,
        NotifSeverity.warning => AppColors.warning,
        NotifSeverity.critical => AppColors.error,
      };

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenH,
          vertical: 6,
        ),
        padding: const EdgeInsets.only(right: AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: AnimatedContainer(
        // motion: 300ms mark-as-read background fade
        duration: AppMotion.markRead,
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenH,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: notification.read
              ? Theme.of(context).cardColor
              : _accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: AppShadows.soft(),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: _accent,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(AppRadius.card),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        children: [
                          Icon(notification.metric.icon, color: _accent),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (!notification.read)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        margin: const EdgeInsets.only(right: 6),
                                        decoration: BoxDecoration(
                                          color: _accent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    Expanded(
                                      child: Text(
                                        notification.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  notification.body,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                Text(
                                  relativeTime(notification.createdAt),
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
