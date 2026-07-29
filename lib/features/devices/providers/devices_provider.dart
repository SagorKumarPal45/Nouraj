import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/device_info.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../services/mqtt_service.dart';

final devicesProvider = Provider<List<DeviceInfo>>((ref) {
  final dash = ref.watch(dashboardProvider);
  final reading = dash.reading;
  final online = dash.mqttState == AppMqttState.connected;

  if (reading == null) {
    return [
      DeviceInfo(
        id: 'NOU-001',
        name: 'Field Node Alpha',
        project: 'Nouroj Demo',
        online: false,
        lastOnline: DateTime.now().subtract(const Duration(hours: 2)),
        signalBars: 1,
      ),
    ];
  }

  return [
    DeviceInfo(
      id: reading.deviceId,
      name: 'Field Node Alpha',
      project: reading.project,
      online: online || dash.mqttState == AppMqttState.connecting,
      lastOnline: reading.timestamp,
      signalBars: online ? 4 : 2,
      lastPayload: reading.rawJson,
    ),
    DeviceInfo(
      id: 'NOU-002',
      name: 'Greenhouse Beta',
      project: reading.project,
      online: false,
      lastOnline: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      signalBars: 0,
      firmware: '1.1.4',
      batteryPercent: 42,
    ),
  ];
});
