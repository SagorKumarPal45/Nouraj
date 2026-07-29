import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/sensor_thresholds.dart';
import '../../../core/providers/core_providers.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/app_notification.dart';
import '../../../models/sensor_reading.dart';
import '../../../services/mqtt_service.dart';
import '../../notifications/providers/notifications_provider.dart';

class DashboardState {
  const DashboardState({
    this.reading,
    this.mqttState = AppMqttState.disconnected,
    this.sparkline = const {},
    this.reconnectSeconds = 0,
    this.loading = true,
    this.error,
  });

  final SensorReading? reading;
  final AppMqttState mqttState;
  final Map<String, List<double>> sparkline;
  final int reconnectSeconds;
  final bool loading;
  final String? error;

  DashboardState copyWith({
    SensorReading? reading,
    AppMqttState? mqttState,
    Map<String, List<double>>? sparkline,
    int? reconnectSeconds,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return DashboardState(
      reading: reading ?? this.reading,
      mqttState: mqttState ?? this.mqttState,
      sparkline: sparkline ?? this.sparkline,
      reconnectSeconds: reconnectSeconds ?? this.reconnectSeconds,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier(this._ref) : super(const DashboardState()) {
    _init();
  }

  final Ref _ref;
  StreamSubscription? _readingSub;
  StreamSubscription? _stateSub;
  Timer? _countdown;
  SensorReading? _prev;

  Future<void> _init() async {
    final repo = _ref.read(sensorRepositoryProvider);
    // Do NOT seed SensorReading.demo() — that forced pump OFF (0) while MQTT had 1.
    state = state.copyWith(loading: true);

    _stateSub = repo.connectionState.listen((s) {
      state = state.copyWith(mqttState: s);
      if (s == AppMqttState.reconnecting) {
        _startCountdown(repo.nextBackoff.inSeconds);
      } else {
        _countdown?.cancel();
        state = state.copyWith(reconnectSeconds: 0);
      }
    });

    _readingSub = repo.readings.listen((reading) {
      _onReading(reading);
    });

    try {
      await repo.connect();
    } catch (_) {
      state = state.copyWith(error: AppStrings.somethingWrong);
    } finally {
      // Don't leave the dashboard on an infinite skeleton if MQTT is slow/offline.
      if (state.loading) {
        state = state.copyWith(loading: false);
      }
    }
  }

  void _startCountdown(int seconds) {
    _countdown?.cancel();
    var left = seconds;
    state = state.copyWith(reconnectSeconds: left);
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      left--;
      if (left <= 0) {
        t.cancel();
        state = state.copyWith(reconnectSeconds: 0);
      } else {
        state = state.copyWith(reconnectSeconds: left);
      }
    });
  }

  void _onReading(SensorReading reading) {
    final sparks = Map<String, List<double>>.from(state.sparkline);
    void push(String k, double v) {
      final list = List<double>.from(sparks[k] ?? []);
      list.add(v);
      if (list.length > 30) list.removeAt(0);
      sparks[k] = list;
    }

    push('temp', reading.temp);
    push('hum', reading.hum);
    push('soil', reading.soilMoisture);
    push('ph', reading.ph);
    push('rain', reading.rain ? 1 : 0);
    push('pump', reading.pumpStat ? 1 : 0);

    _maybeNotify(reading);
    _prev = reading;
    state = state.copyWith(
      reading: reading,
      sparkline: sparks,
      loading: false,
      clearError: true,
    );
  }

  void _maybeNotify(SensorReading reading) {
    final notif = _ref.read(notificationsProvider.notifier);
    final prefs = _ref.read(storageServiceProvider);
    final prev = _prev;

    if (prefs.prefTemp &&
        reading.temp >= 38 &&
        (prev == null || prev.temp < 38)) {
      notif.addThresholdAlert(
        title: AppStrings.highTempAlert,
        body: '${reading.temp.toStringAsFixed(1)}°C exceeds critical threshold.',
        severity: NotifSeverity.critical,
        metric: SensorMetric.temperature,
      );
    }
    if (prefs.prefMoisture &&
        reading.soilMoisture < 20 &&
        (prev == null || prev.soilMoisture >= 20)) {
      notif.addThresholdAlert(
        title: AppStrings.lowMoistureAlert,
        body:
            'Soil moisture at ${reading.soilMoisture.toStringAsFixed(0)}% — irrigate soon.',
        severity: NotifSeverity.warning,
        metric: SensorMetric.soilMoisture,
      );
    }
    if (prefs.prefRain && reading.rain && (prev == null || !prev.rain)) {
      notif.addThresholdAlert(
        title: AppStrings.heavyRain,
        body: 'Rain detected at device ${reading.deviceId}.',
        severity: NotifSeverity.info,
        metric: SensorMetric.rain,
      );
    }
    if (prefs.prefPump &&
        prev != null &&
        prev.pumpStat != reading.pumpStat) {
      notif.addThresholdAlert(
        title: AppStrings.pumpEvent,
        body: 'Pump is now ${reading.pumpStat ? "ON" : "OFF"}.',
        severity: NotifSeverity.info,
        metric: SensorMetric.pump,
      );
    }
  }

  Map<String, List<double>> _seedSparklines(SensorReading r) {
    final rnd = Random(7);
    List<double> series(double base, double amp) => List.generate(
          20,
          (i) => base + (rnd.nextDouble() - 0.5) * amp,
        );
    return {
      'temp': series(r.temp, 2),
      'hum': series(r.hum, 5),
      'soil': series(r.soilMoisture, 6),
      'ph': series(r.ph, 0.3),
      'rain': List.filled(20, r.rain ? 1.0 : 0.0),
      'pump': List.filled(20, r.pumpStat ? 1.0 : 0.0),
    };
  }

  Future<void> retry() async {
    state = state.copyWith(clearError: true);
    await _ref.read(sensorRepositoryProvider).connect();
  }

  Future<void> refresh() async {
    await retry();
  }

  @override
  void dispose() {
    _readingSub?.cancel();
    _stateSub?.cancel();
    _countdown?.cancel();
    super.dispose();
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier(ref);
});

/// Scoped selects so only the changed card rebuilds.
final tempReadingProvider = Provider<double?>((ref) {
  return ref.watch(dashboardProvider.select((s) => s.reading?.temp));
});

final humidityReadingProvider = Provider<double?>((ref) {
  return ref.watch(dashboardProvider.select((s) => s.reading?.hum));
});

final soilReadingProvider = Provider<double?>((ref) {
  return ref.watch(dashboardProvider.select((s) => s.reading?.soilMoisture));
});

final rainReadingProvider = Provider<bool?>((ref) {
  return ref.watch(dashboardProvider.select((s) => s.reading?.rain));
});

final pumpReadingProvider = Provider<bool?>((ref) {
  return ref.watch(dashboardProvider.select((s) => s.reading?.pumpStat));
});

final phReadingProvider = Provider<double?>((ref) {
  return ref.watch(dashboardProvider.select((s) => s.reading?.ph));
});

final mqttStateProvider = Provider<AppMqttState>((ref) {
  return ref.watch(dashboardProvider.select((s) => s.mqttState));
});

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._ref) : super(ThemeMode.system) {
    final mode = _ref.read(storageServiceProvider).themeMode;
    state = switch (mode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  final Ref _ref;

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final key = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _ref.read(storageServiceProvider).setThemeMode(key);
  }
}
