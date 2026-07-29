import '../models/sensor_reading.dart';
import '../services/mqtt_service.dart';

abstract class SensorRepository {
  Stream<SensorReading> get readings;
  Stream<AppMqttState> get connectionState;
  AppMqttState get currentState;
  Duration get nextBackoff;
  int get reconnectAttempt;
  Future<void> connect();
  Future<void> disconnect();
  Future<void> dispose();
}

class MqttSensorRepository implements SensorRepository {
  MqttSensorRepository(this._mqtt);

  final MqttService _mqtt;

  @override
  Stream<SensorReading> get readings => _mqtt.readings;

  @override
  Stream<AppMqttState> get connectionState => _mqtt.connectionState;

  @override
  AppMqttState get currentState => _mqtt.currentState;

  @override
  Duration get nextBackoff => _mqtt.nextBackoff;

  @override
  int get reconnectAttempt => _mqtt.reconnectAttempt;

  @override
  Future<void> connect() => _mqtt.connect();

  @override
  Future<void> disconnect() => _mqtt.disconnect();

  @override
  Future<void> dispose() => _mqtt.dispose();
}
