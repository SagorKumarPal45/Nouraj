import 'package:dio/dio.dart';

import '../core/constants/app_config.dart';
import '../core/constants/sensor_thresholds.dart';
import '../models/history_point.dart';

/// Thin Dio client — screens never touch this directly.
class ApiClient {
  ApiClient({Dio? dio})
      : dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: AppConfig.apiTimeout,
                receiveTimeout: AppConfig.apiTimeout,
              ),
            );

  final Dio dio;
}

abstract class HistoryRepository {
  Future<List<HistoryPoint>> fetchHistory({
    required SensorMetric metric,
    required HistoryRange range,
    DateTime? jumpTo,
  });
}

/// REST history — falls back to deterministic synthetic series when API is down
/// so charts remain demoable offline. Server remains source of truth when online.
class RestHistoryRepository implements HistoryRepository {
  RestHistoryRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<HistoryPoint>> fetchHistory({
    required SensorMetric metric,
    required HistoryRange range,
    DateTime? jumpTo,
  }) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        '/history',
        queryParameters: {
          'metric': metric.name,
          'range': range.name,
          if (jumpTo != null) 'from': jumpTo.toIso8601String(),
        },
      );
      final list = (res.data?['points'] as List?) ?? [];
      return list
          .map(
            (e) => HistoryPoint(
              time: DateTime.parse('${e['t']}'),
              value: (e['v'] as num).toDouble(),
            ),
          )
          .toList();
    } catch (_) {
      return _synthetic(metric, range, jumpTo);
    }
  }

  List<HistoryPoint> _synthetic(
    SensorMetric metric,
    HistoryRange range,
    DateTime? jumpTo,
  ) {
    final now = jumpTo ?? DateTime.now();
    final count = switch (range) {
      HistoryRange.h24 => 48,
      HistoryRange.d7 => 84,
      HistoryRange.d30 => 120,
    };
    final step = switch (range) {
      HistoryRange.h24 => const Duration(minutes: 30),
      HistoryRange.d7 => const Duration(hours: 2),
      HistoryRange.d30 => const Duration(hours: 6),
    };
    final base = switch (metric) {
      SensorMetric.temperature => 28.0,
      SensorMetric.humidity => 60.0,
      SensorMetric.soilMoisture => 45.0,
      SensorMetric.ph => 6.8,
      SensorMetric.rain => 0.0,
      SensorMetric.pump => 0.0,
    };
    final amp = switch (metric) {
      SensorMetric.temperature => 6.0,
      SensorMetric.humidity => 15.0,
      SensorMetric.soilMoisture => 18.0,
      SensorMetric.ph => 0.8,
      _ => 1.0,
    };

    return List.generate(count, (i) {
      final t = now.subtract(step * (count - 1 - i));
      final wave = amp * (0.6 * (i % 7) / 7 + 0.4 * ((i % 11) / 11));
      return HistoryPoint(time: t, value: base + wave - amp / 2);
    });
  }
}
