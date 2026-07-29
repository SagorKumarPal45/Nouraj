import 'package:shared_preferences/shared_preferences.dart';

/// Session / theme / locale only — never sensor history.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _kOnboarded = 'onboarded';
  static const _kRemember = 'remember_me';
  static const _kEmail = 'saved_email';
  static const _kLoggedIn = 'logged_in';
  static const _kTheme = 'theme_mode'; // light|dark|system
  static const _kLocale = 'locale';
  static const _kUserName = 'user_first_name';
  static const _kUserEmail = 'user_email';
  static const _kPrefPump = 'pref_pump';
  static const _kPrefRain = 'pref_rain';
  static const _kPrefTemp = 'pref_temp';
  static const _kPrefMoisture = 'pref_moisture';
  static const _kMqttUser = 'mqtt_user';
  static const _kMqttPass = 'mqtt_pass';
  static const _kAdvanced = 'mqtt_advanced';

  bool get onboarded => _prefs.getBool(_kOnboarded) ?? false;
  Future<void> setOnboarded(bool v) => _prefs.setBool(_kOnboarded, v);

  bool get rememberMe => _prefs.getBool(_kRemember) ?? false;
  Future<void> setRememberMe(bool v) => _prefs.setBool(_kRemember, v);

  String? get savedEmail => _prefs.getString(_kEmail);
  Future<void> setSavedEmail(String? v) async {
    if (v == null) {
      await _prefs.remove(_kEmail);
    } else {
      await _prefs.setString(_kEmail, v);
    }
  }

  bool get isLoggedIn => _prefs.getBool(_kLoggedIn) ?? false;
  Future<void> setLoggedIn(bool v) => _prefs.setBool(_kLoggedIn, v);

  String get themeMode => _prefs.getString(_kTheme) ?? 'system';
  Future<void> setThemeMode(String v) => _prefs.setString(_kTheme, v);

  String get locale => _prefs.getString(_kLocale) ?? 'en';
  Future<void> setLocale(String v) => _prefs.setString(_kLocale, v);

  String get userFirstName => _prefs.getString(_kUserName) ?? 'Farmer';
  Future<void> setUserFirstName(String v) => _prefs.setString(_kUserName, v);

  String get userEmail =>
      _prefs.getString(_kUserEmail) ?? 'farmer@nouroj.app';
  Future<void> setUserEmail(String v) => _prefs.setString(_kUserEmail, v);

  bool get prefPump => _prefs.getBool(_kPrefPump) ?? true;
  bool get prefRain => _prefs.getBool(_kPrefRain) ?? true;
  bool get prefTemp => _prefs.getBool(_kPrefTemp) ?? true;
  bool get prefMoisture => _prefs.getBool(_kPrefMoisture) ?? true;

  Future<void> setPrefPump(bool v) => _prefs.setBool(_kPrefPump, v);
  Future<void> setPrefRain(bool v) => _prefs.setBool(_kPrefRain, v);
  Future<void> setPrefTemp(bool v) => _prefs.setBool(_kPrefTemp, v);
  Future<void> setPrefMoisture(bool v) => _prefs.setBool(_kPrefMoisture, v);

  String? get mqttUsername => _prefs.getString(_kMqttUser);
  String? get mqttPassword => _prefs.getString(_kMqttPass);
  Future<void> setMqttCredentials(String user, String pass) async {
    await _prefs.setString(_kMqttUser, user);
    await _prefs.setString(_kMqttPass, pass);
  }

  bool get mqttAdvanced => _prefs.getBool(_kAdvanced) ?? false;
  Future<void> setMqttAdvanced(bool v) => _prefs.setBool(_kAdvanced, v);

  Future<void> clearSession() async {
    await _prefs.setBool(_kLoggedIn, false);
    if (!rememberMe) await _prefs.remove(_kEmail);
  }
}
