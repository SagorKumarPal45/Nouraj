# Nouroj

Smart Agriculture IoT monitoring — Flutter flagship client for live MQTT sensors, history charts, devices, and alerts.

## Run

```bash
flutter pub get
flutter run
```

Demo login: `farmer@nouroj.app` / `nouroj123`

## MQTT

- Broker: `mqtt.innospherebd.com:443` (Secure WebSocket path `/wss`)
- Topic: `nouroj/sensors` (also listens on `nouroj/#`)
- Credentials: edit `lib/core/constants/app_config.dart` or Settings → Advanced

Expected payload:

```json
{
  "project": "Nouroj",
  "device_id": "NOU-001",
  "data": {
    "temp": 28.4,
    "hum": 62,
    "rain": 0,
    "soil_moisture": 45,
    "pump_stat": 0,
    "ph": 6.8
  }
}
```

When the broker is unreachable, the dashboard streams a gentle demo heartbeat so UI polish remains visible.

## Architecture

`presentation → domain → data` with Riverpod providers, repository interfaces (`SensorRepository`, `HistoryRepository`, `AuthRepository`), and MQTT/REST implementations. Sensor history is never cached in `shared_preferences` — only session/theme/locale.
