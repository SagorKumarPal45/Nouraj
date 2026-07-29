import 'package:equatable/equatable.dart';

import '../core/constants/sensor_thresholds.dart';

enum NotifSeverity { info, warning, critical }

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.severity,
    required this.metric,
    required this.createdAt,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final NotifSeverity severity;
  final SensorMetric metric;
  final DateTime createdAt;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        title: title,
        body: body,
        severity: severity,
        metric: metric,
        createdAt: createdAt,
        read: read ?? this.read,
      );

  @override
  List<Object?> get props => [id, title, body, severity, metric, createdAt, read];
}
