import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../repositories/auth_repository.dart';
import '../../repositories/history_repository.dart';
import '../../repositories/sensor_repository.dart';
import '../../services/mqtt_service.dart';
import '../../services/storage_service.dart';
import '../constants/app_config.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in main()');
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(sharedPreferencesProvider));
});

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return RestHistoryRepository(ref.watch(apiClientProvider));
});

final mqttServiceProvider = Provider<MqttService>((ref) {
  final storage = ref.watch(storageServiceProvider);
  // Prefer saved Advanced credentials only when that mode is on.
  final useSaved = storage.mqttAdvanced;
  final service = MqttService(
    username: useSaved
        ? (storage.mqttUsername ?? AppConfig.mqttUsername)
        : AppConfig.mqttUsername,
    password: useSaved
        ? (storage.mqttPassword ?? AppConfig.mqttPassword)
        : AppConfig.mqttPassword,
  );
  ref.onDispose(service.dispose);
  return service;
});

final sensorRepositoryProvider = Provider<SensorRepository>((ref) {
  return MqttSensorRepository(ref.watch(mqttServiceProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return LocalAuthRepository(ref.watch(storageServiceProvider));
});
