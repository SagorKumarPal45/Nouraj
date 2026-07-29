import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/sensor_thresholds.dart';
import '../../../models/app_notification.dart';

class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier() : super(_seed());

  static List<AppNotification> _seed() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'n1',
        title: 'Welcome to Nouroj',
        body: 'Your farm dashboard is ready. Live sensors will appear shortly.',
        severity: NotifSeverity.info,
        metric: SensorMetric.temperature,
        createdAt: now.subtract(const Duration(minutes: 12)),
      ),
      AppNotification(
        id: 'n2',
        title: 'Soil check recommended',
        body: 'Yesterday evening moisture dipped near the low threshold.',
        severity: NotifSeverity.warning,
        metric: SensorMetric.soilMoisture,
        createdAt: now.subtract(const Duration(hours: 26)),
        read: true,
      ),
    ];
  }

  int get unreadCount => state.where((n) => !n.read).length;

  void addThresholdAlert({
    required String title,
    required String body,
    required NotifSeverity severity,
    required SensorMetric metric,
  }) {
    final n = AppNotification(
      id: const Uuid().v4(),
      title: title,
      body: body,
      severity: severity,
      metric: metric,
      createdAt: DateTime.now(),
    );
    state = [n, ...state];
  }

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(read: true) else n,
    ];
  }

  void markAllRead() {
    state = [for (final n in state) n.copyWith(read: true)];
  }

  void dismiss(String id) {
    state = state.where((n) => n.id != id).toList();
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotification>>((ref) {
  return NotificationsNotifier();
});

final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider.select((list) {
    return list.where((n) => !n.read).length;
  }));
});
