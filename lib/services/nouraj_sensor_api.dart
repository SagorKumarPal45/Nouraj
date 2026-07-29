import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import '../core/constants/app_config.dart';

/// One row from Nouraj `nouroj.sensors` table.
class NourajSensorRecord extends Equatable {
  const NourajSensorRecord({
    required this.id,
    required this.createdAt,
    this.project,
    this.deviceId,
    this.temp,
    this.hum,
    this.rain,
    this.soilMoisture,
    this.pumpStat,
    this.ph,
  });

  final int id;
  final DateTime createdAt;
  final String? project;
  final String? deviceId;
  final double? temp;
  final double? hum;
  final num? rain;
  final double? soilMoisture;
  final num? pumpStat;
  final double? ph;

  factory NourajSensorRecord.fromJson(Map<String, dynamic> json) {
    final data = _parseData(json['data']);
    double? d(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse('$v');
    }

    num? n(dynamic v) {
      if (v == null) return null;
      if (v is num) return v;
      return num.tryParse('$v');
    }

    return NourajSensorRecord(
      id: (json['id'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse('${json['created_at']}') ?? DateTime.now(),
      project: json['project']?.toString(),
      deviceId: json['device_id']?.toString(),
      temp: d(data['temp'] ?? data['temperature']),
      hum: d(data['hum'] ?? data['humidity']),
      rain: n(data['rain']),
      soilMoisture: d(data['soil_moisture'] ?? data['soil']),
      pumpStat: n(data['pump_stat'] ?? data['pump']),
      ph: d(data['ph'] ?? data['pH']),
    );
  }

  static Map<String, dynamic> _parseData(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return raw.cast<String, dynamic>();
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return decoded.cast<String, dynamic>();
      } catch (_) {}
    }
    return const {};
  }

  List<String> toCsvCells() => [
        '$id',
        createdAt.toIso8601String(),
        project ?? '',
        deviceId ?? '',
        temp?.toString() ?? '',
        hum?.toString() ?? '',
        rain?.toString() ?? '',
        soilMoisture?.toString() ?? '',
        pumpStat?.toString() ?? '',
        ph?.toString() ?? '',
      ];

  @override
  List<Object?> get props => [id, createdAt];
}

class NourajSearchResult {
  const NourajSearchResult({
    required this.count,
    required this.searchMode,
    required this.records,
  });

  final int count;
  final String searchMode;
  final List<NourajSensorRecord> records;
}

/// Client for https://nouroj.innospherebd.com sensor search API.
class NourajSensorApi {
  NourajSensorApi({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: AppConfig.apiTimeout,
                receiveTimeout: AppConfig.apiTimeout,
                responseType: ResponseType.json,
              ),
            );

  final Dio _dio;

  Future<NourajSearchResult> searchByDate({
    required int day,
    required int month,
    required int year,
  }) {
    return _get(
      '/api/sensors/search/by-date',
      {'day': day, 'month': month, 'year': year},
    );
  }

  Future<NourajSearchResult> searchByDateRange({
    required DateTime start,
    required DateTime end,
  }) {
    String ymd(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    return _get(
      '/api/sensors/search/by-date-range',
      {'start_date': ymd(start), 'end_date': ymd(end)},
    );
  }

  Future<NourajSearchResult> searchByDayMonth({
    required int day,
    required int month,
  }) {
    return _get(
      '/api/sensors/search/by-day-month',
      {'day': day, 'month': month},
    );
  }

  Future<NourajSearchResult> _get(
    String path,
    Map<String, dynamic> query,
  ) async {
    final res = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    final body = res.data ?? {};
    final list = (body['data'] as List?) ?? const [];
    return NourajSearchResult(
      count: (body['count'] as num?)?.toInt() ?? list.length,
      searchMode: '${body['search_mode'] ?? ''}',
      records: list
          .whereType<Map>()
          .map((e) => NourajSensorRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
