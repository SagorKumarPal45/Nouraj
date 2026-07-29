import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_config.dart';
import '../models/sensor_reading.dart';

/// App-level connection UX states (separate from mqtt_client's enum).
enum AppMqttState {
  disconnected,
  connecting,
  connected,
  reconnecting,
}

/// Secure WebSocket MQTT client with exponential backoff reconnect.
/// Why backoff: hammering a broker after network blips worsens outages;
/// 1→2→4→8s capped at 30s matches the product reconnect banner UX.
class MqttService {
  MqttService({
    String? host,
    int? port,
    String? topic,
    String? username,
    String? password,
  })  : host = host ?? AppConfig.mqttHost,
        port = port ?? AppConfig.mqttPort,
        topic = topic ?? AppConfig.mqttTopic,
        username = username ?? AppConfig.mqttUsername,
        password = password ?? AppConfig.mqttPassword;

  final String host;
  final int port;
  final String topic;
  final String username;
  final String password;

  MqttServerClient? _client;
  final _readingsController = StreamController<SensorReading>.broadcast();
  final _stateController = StreamController<AppMqttState>.broadcast();
  Timer? _reconnectTimer;
  int _attempt = 0;
  bool _disposed = false;
  bool _manualDisconnect = false;
  AppMqttState _current = AppMqttState.disconnected;

  Stream<SensorReading> get readings => _readingsController.stream;
  Stream<AppMqttState> get connectionState => _stateController.stream;
  AppMqttState get currentState => _current;
  int get reconnectAttempt => _attempt;

  Duration get nextBackoff {
    final secs = min(30, pow(2, max(0, _attempt)).toInt());
    return Duration(seconds: max(1, secs));
  }

  void _emitState(AppMqttState state) {
    _current = state;
    if (!_stateController.isClosed) _stateController.add(state);
  }

  /// mqtt_client WebSocket requires a full ws/wss URI (scheme + path).
  String get _brokerWsUrl {
    if (host.startsWith('ws://') || host.startsWith('wss://')) return host;
    final path = AppConfig.mqttPath.startsWith('/')
        ? AppConfig.mqttPath
        : '/${AppConfig.mqttPath}';
    return 'wss://$host$path';
  }

  Future<void> connect() async {
    if (_disposed) return;
    _manualDisconnect = false;
    _reconnectTimer?.cancel();

    _emitState(
      _attempt > 0 ? AppMqttState.reconnecting : AppMqttState.connecting,
    );

    final clientId = '${AppConfig.mqttClientIdPrefix}${const Uuid().v4()}';

    // WSS on 443 — full URL required, e.g. wss://host/wss
    final client = MqttServerClient(_brokerWsUrl, clientId);
    client.useWebSocket = true;
    client.port = port;
    client.keepAlivePeriod = 30;
    client.autoReconnect = false; // we own reconnect for banner UX
    client.logging(on: kDebugMode);
    client.onDisconnected = _onDisconnected;
    client.onConnected = _onConnected;
    client.setProtocolV311();
    client.websocketProtocols = MqttClientConstants.protocolsSingleDefault;
    _client = client;

    try {
      await client
          .connect(username, password)
          .timeout(const Duration(seconds: 12));

      if (client.connectionStatus?.state != MqttConnectionState.connected) {
        throw Exception('MQTT connect failed: ${client.connectionStatus}');
      }

      // Exact topic + project wildcard so ESP payloads are not missed.
      client.subscribe(topic, MqttQos.atLeastOnce);
      client.subscribe('nouroj/#', MqttQos.atLeastOnce);
      client.updates?.listen(_onMessage);
      _attempt = 0;
      _emitState(AppMqttState.connected);
    } catch (e, st) {
      debugPrint('MQTT connect error: $e\n$st');
      _scheduleReconnect();
    }
  }

  void _onConnected() {
    _attempt = 0;
    _emitState(AppMqttState.connected);
  }

  void _onDisconnected() {
    if (_disposed || _manualDisconnect) {
      _emitState(AppMqttState.disconnected);
      return;
    }
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed || _manualDisconnect) return;
    _emitState(AppMqttState.reconnecting);
    _reconnectTimer?.cancel();
    final delay = nextBackoff;
    _attempt++;
    // Why: banner shows countdown; next attempt uses capped exponential backoff.
    _reconnectTimer = Timer(delay, () {
      if (!_disposed && !_manualDisconnect) connect();
    });
  }

  void _onMessage(List<MqttReceivedMessage<MqttMessage>> messages) {
    for (final msg in messages) {
      final pub = msg.payload as MqttPublishMessage;
      final payload =
          MqttPublishPayload.bytesToStringAsString(pub.payload.message);
      try {
        final decoded = jsonDecode(payload);
        if (decoded is! Map) {
          debugPrint('MQTT payload is not a JSON object: $payload');
          continue;
        }
        final map = Map<String, dynamic>.from(decoded);
        final reading = SensorReading.fromMqttJson(map);
        debugPrint(
          'MQTT sensor ${reading.deviceId}: pump=${reading.pumpStat ? 1 : 0} '
          'temp=${reading.temp} soil=${reading.soilMoisture}',
        );
        if (!_readingsController.isClosed) _readingsController.add(reading);
      } catch (e) {
        debugPrint('MQTT payload parse error: $e — raw: $payload');
      }
    }
  }

  /// Push a simulated reading (used when broker unreachable during demo).
  void publishDemoReading(SensorReading reading) {
    if (!_readingsController.isClosed) _readingsController.add(reading);
  }

  Future<void> disconnect() async {
    _manualDisconnect = true;
    _reconnectTimer?.cancel();
    try {
      _client?.disconnect();
    } catch (_) {}
    _emitState(AppMqttState.disconnected);
  }

  Future<void> dispose() async {
    _disposed = true;
    await disconnect();
    await _readingsController.close();
    await _stateController.close();
  }
}
