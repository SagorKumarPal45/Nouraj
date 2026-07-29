/// App-wide configuration. MQTT credentials can be overridden in Settings → Advanced.
class AppConfig {
  AppConfig._();

  static const String appName = 'Nouroj';
  static const String tagline = 'Smart Agriculture Monitoring';
  static const String version = '1.0.0';

  // MQTT Secure WebSocket — production broker
  static const String mqttHost = 'mqtt.innospherebd.com';
  static const int mqttPort = 443;
  static const String mqttPath = '/wss';
  static const String mqttTopic = 'nouroj/sensors';
  static const String mqttClientIdPrefix = 'nou_';

  /// Default broker credentials — override via Advanced settings.
  static const String mqttUsername = 'mqttuser';
  static const String mqttPassword = 'sunnyvai@19580';

  /// Nouraj Sensor REST API — https://nouroj.innospherebd.com/docs
  static const String apiBaseUrl = 'https://nouroj.innospherebd.com';
  static const Duration apiTimeout = Duration(seconds: 90);

  /// AgriVision AI — embedded website (same as browser).
  static const String agriVisionWebUrl = 'https://cropdisease300809.web.app/';

  /// Demo login for first-run (email/password). Replace with real auth later.
  static const String demoEmail = 'farmer@nouroj.app';
  static const String demoPassword = 'nouroj123';
}
