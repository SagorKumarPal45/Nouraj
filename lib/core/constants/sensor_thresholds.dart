import '../../theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Thresholds that drive status chips and local notification generation.
class SensorThresholds {
  SensorThresholds._();

  // Temperature °C
  static const double tempLow = 10;
  static const double tempHigh = 35;
  static const double tempCritical = 38;

  // Humidity %
  static const double humidityLow = 30;
  static const double humidityHigh = 85;

  // Soil moisture %
  static const double soilLow = 20;
  static const double soilHigh = 80;
  static const double soilCritical = 10;

  // pH
  static const double phAcidic = 6.0;
  static const double phAlkaline = 7.5;
  static const double phCriticalLow = 5.0;
  static const double phCriticalHigh = 8.5;
}

enum SensorMetric {
  temperature,
  humidity,
  soilMoisture,
  rain,
  pump,
  ph,
}

enum SensorStatus { normal, low, high, critical }

extension SensorMetricX on SensorMetric {
  String get unit => switch (this) {
        SensorMetric.temperature => '°C',
        SensorMetric.humidity => '%',
        SensorMetric.soilMoisture => '%',
        SensorMetric.rain => '',
        SensorMetric.pump => '',
        SensorMetric.ph => 'pH',
      };

  String get labelKey => switch (this) {
        SensorMetric.temperature => 'metricTemp',
        SensorMetric.humidity => 'metricHumidity',
        SensorMetric.soilMoisture => 'metricSoil',
        SensorMetric.rain => 'metricRain',
        SensorMetric.pump => 'metricPump',
        SensorMetric.ph => 'metricPh',
      };

  Color get accent => switch (this) {
        SensorMetric.temperature => AppColors.temp,
        SensorMetric.humidity => AppColors.humidity,
        SensorMetric.soilMoisture => AppColors.soil,
        SensorMetric.rain => AppColors.rain,
        SensorMetric.pump => AppColors.pump,
        SensorMetric.ph => AppColors.ph,
      };

  IconData get icon => switch (this) {
        SensorMetric.temperature => Icons.thermostat_rounded,
        SensorMetric.humidity => Icons.water_drop_outlined,
        SensorMetric.soilMoisture => Icons.grass_rounded,
        SensorMetric.rain => Icons.cloudy_snowing,
        SensorMetric.pump => Icons.water_rounded,
        SensorMetric.ph => Icons.science_outlined,
      };
}

extension SensorStatusX on SensorStatus {
  String get labelKey => switch (this) {
        SensorStatus.normal => 'statusNormal',
        SensorStatus.low => 'statusLow',
        SensorStatus.high => 'statusHigh',
        SensorStatus.critical => 'statusCritical',
      };

  Color get color => switch (this) {
        SensorStatus.normal => AppColors.secondary,
        SensorStatus.low => AppColors.warning,
        SensorStatus.high => AppColors.warning,
        SensorStatus.critical => AppColors.error,
      };
}
