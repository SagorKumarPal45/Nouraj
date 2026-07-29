import 'dart:convert';

import 'package:equatable/equatable.dart';

import '../core/constants/sensor_thresholds.dart';

/// Latest MQTT sensor snapshot. Server is source of truth — never cached to disk.
class SensorReading extends Equatable {
  const SensorReading({
    required this.project,
    required this.deviceId,
    required this.temp,
    required this.hum,
    required this.rain,
    required this.soilMoisture,
    required this.pumpStat,
    required this.ph,
    required this.timestamp,
    this.rawJson = const {},
  });

  final String project;
  final String deviceId;
  final double temp;
  final double hum;
  final bool rain;
  final double soilMoisture;
  final bool pumpStat;
  final double ph;
  final DateTime timestamp;
  final Map<String, dynamic> rawJson;

  factory SensorReading.fromMqttJson(Map<String, dynamic> json) {
    // Devices may put metrics under `data` and/or at the payload root.
    final nested = _asMap(json['data']);
    dynamic pick(List<String> keys) {
      for (final key in keys) {
        if (nested != null && nested[key] != null) return nested[key];
        if (json[key] != null) return json[key];
      }
      // Explicit 0/false still counts — only skip missing keys.
      for (final key in keys) {
        if (nested != null && nested.containsKey(key)) return nested[key];
        if (json.containsKey(key)) return json[key];
      }
      return null;
    }

    return SensorReading(
      project: '${json['project'] ?? nested?['project'] ?? 'Nouroj'}',
      deviceId:
          '${json['device_id'] ?? json['deviceId'] ?? nested?['device_id'] ?? 'unknown'}',
      temp: _toDouble(pick(['temp', 'temperature', 'Temp'])),
      hum: _toDouble(pick(['hum', 'humidity', 'Humidity'])),
      rain: _toBool(pick(['rain', 'rain_stat', 'rainStatus', 'is_rain'])),
      soilMoisture: _toDouble(
        pick(['soil_moisture', 'soil', 'soilMoisture', 'moisture']),
      ),
      // Contract: MQTT 1 → ON, 0 → OFF
      pumpStat: _pumpIsOn(
        pick([
          'pump_stat',
          'pump_status',
          'pumpStatus',
          'pump_state',
          'pump',
          'relay',
          'relay_stat',
          'motor',
          'motor_stat',
          'motor_status',
        ]),
      ),
      ph: _toDouble(pick(['ph', 'pH', 'PH'])),
      timestamp: DateTime.now(),
      rawJson: json,
    );
  }

  /// Motor/pump: MQTT `1` = ON, `0` = OFF.
  static bool _pumpIsOn(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    if (v is num) return v != 0; // 1 → ON, 0 → OFF
    final s = '$v'.trim().toLowerCase();
    if (s == '1' || s == 'on' || s == 'true' || s == 'yes') return true;
    if (s == '0' || s == 'off' || s == 'false' || s == 'no') return false;
    final n = num.tryParse(s);
    return n != null && n != 0;
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    if (value is String && value.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map) return decoded.cast<String, dynamic>();
      } catch (_) {}
    }
    return null;
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    if (v is bool) return v ? 1 : 0;
    return double.tryParse('$v'.trim()) ?? 0;
  }

  static bool _toBool(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = '$v'.trim().toLowerCase();
    if (s == 'true' || s == '1' || s == 'on' || s == 'yes') return true;
    if (s == 'false' || s == '0' || s == 'off' || s == 'no' || s == '' || s == 'null') {
      return false;
    }
    final n = num.tryParse(s);
    if (n != null) return n != 0;
    return false;
  }

  SensorReading copyWith({
    double? temp,
    double? hum,
    bool? rain,
    double? soilMoisture,
    bool? pumpStat,
    double? ph,
    DateTime? timestamp,
  }) {
    return SensorReading(
      project: project,
      deviceId: deviceId,
      temp: temp ?? this.temp,
      hum: hum ?? this.hum,
      rain: rain ?? this.rain,
      soilMoisture: soilMoisture ?? this.soilMoisture,
      pumpStat: pumpStat ?? this.pumpStat,
      ph: ph ?? this.ph,
      timestamp: timestamp ?? this.timestamp,
      rawJson: rawJson,
    );
  }

  double valueFor(SensorMetric metric) => switch (metric) {
        SensorMetric.temperature => temp,
        SensorMetric.humidity => hum,
        SensorMetric.soilMoisture => soilMoisture,
        SensorMetric.rain => rain ? 1 : 0,
        SensorMetric.pump => pumpStat ? 1 : 0,
        SensorMetric.ph => ph,
      };

  SensorStatus statusFor(SensorMetric metric) {
    switch (metric) {
      case SensorMetric.temperature:
        if (temp >= SensorThresholds.tempCritical) return SensorStatus.critical;
        if (temp >= SensorThresholds.tempHigh) return SensorStatus.high;
        if (temp <= SensorThresholds.tempLow) return SensorStatus.low;
        return SensorStatus.normal;
      case SensorMetric.humidity:
        if (hum >= SensorThresholds.humidityHigh) return SensorStatus.high;
        if (hum <= SensorThresholds.humidityLow) return SensorStatus.low;
        return SensorStatus.normal;
      case SensorMetric.soilMoisture:
        if (soilMoisture <= SensorThresholds.soilCritical) {
          return SensorStatus.critical;
        }
        if (soilMoisture <= SensorThresholds.soilLow) return SensorStatus.low;
        if (soilMoisture >= SensorThresholds.soilHigh) return SensorStatus.high;
        return SensorStatus.normal;
      case SensorMetric.ph:
        if (ph <= SensorThresholds.phCriticalLow ||
            ph >= SensorThresholds.phCriticalHigh) {
          return SensorStatus.critical;
        }
        if (ph < SensorThresholds.phAcidic) return SensorStatus.low;
        if (ph > SensorThresholds.phAlkaline) return SensorStatus.high;
        return SensorStatus.normal;
      case SensorMetric.rain:
        return rain ? SensorStatus.high : SensorStatus.normal;
      case SensorMetric.pump:
        return SensorStatus.normal;
    }
  }

  static SensorReading demo() => SensorReading(
        project: 'Nouroj Demo',
        deviceId: 'NOU-001',
        temp: 28.4,
        hum: 62,
        rain: false,
        soilMoisture: 45,
        pumpStat: false,
        ph: 6.8,
        timestamp: DateTime.now(),
        rawJson: const {
          'project': 'Nouroj Demo',
          'device_id': 'NOU-001',
          'data': {
            'temp': 28.4,
            'hum': 62,
            'rain': 0,
            'soil_moisture': 45,
            'pump_stat': 0,
            'ph': 6.8,
          },
        },
      );

  @override
  List<Object?> get props => [
        project,
        deviceId,
        temp,
        hum,
        rain,
        soilMoisture,
        pumpStat,
        ph,
        timestamp,
      ];
}
