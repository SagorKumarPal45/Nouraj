/// Localization-ready string catalog (English). Swap for ARB later.
class AppStrings {
  AppStrings._();

  static const String appName = 'Nouroj';
  static const String tagline = 'Smart Agriculture Monitoring';

  // Onboarding
  static const String onboard1Title = 'Monitor Your Farm in Real-Time';
  static const String onboard1Body =
      'Live sensor streams from every corner of your field — temperature, soil, rain, and more.';
  static const String onboard2Title = 'Instant Alerts, Zero Guesswork';
  static const String onboard2Body =
      'Critical thresholds trigger smart notifications so you act before crops suffer.';
  static const String onboard3Title = 'Data-Driven Decisions';
  static const String onboard3Body =
      'Charts, history, and trends turn raw IoT data into clear farming insight.';
  static const String skip = 'Skip';
  static const String next = 'Next';
  static const String getStarted = 'Get Started';

  // Auth
  static const String email = 'Email';
  static const String password = 'Password';
  static const String rememberMe = 'Remember Me';
  static const String forgotPassword = 'Forgot Password?';
  static const String login = 'Login';
  static const String loginError = 'Invalid email or password. Please try again.';
  static const String emailRequired = 'Email is required';
  static const String emailInvalid = 'Enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordShort = 'Password must be at least 6 characters';

  // Nav
  static const String navDashboard = 'Dashboard';
  static const String navHistory = 'History';
  static const String navDevices = 'Devices';
  static const String navNotifications = 'Alerts';
  static const String navProfile = 'Profile';

  // Dashboard
  static const String goodMorning = 'Good Morning';
  static const String goodAfternoon = 'Good Afternoon';
  static const String goodEvening = 'Good Evening';
  static const String connecting = 'Connecting...';
  static const String connected = 'Connected';
  static const String disconnected = 'Disconnected';
  static const String reconnecting = 'Reconnecting...';
  static const String retry = 'Retry';
  static const String addDevice = 'Add Device';
  static const String quickActions = 'Quick Actions';
  static const String exportCsv = 'Export Data';
  static const String exportConfirm = 'Export this range as CSV?';
  static const String exportSuccess = 'Export ready';
  static const String share = 'Share';
  static const String downloadDataTitle = 'Download sensor data';
  static const String downloadDataSubtitle =
      'Pick a date or range, then save as CSV or Excel (XLSX) from the Nouraj server.';
  static const String singleDate = 'One day';
  static const String dateRange = 'Date range';
  static const String pickDate = 'Date';
  static const String startDate = 'From';
  static const String endDate = 'To';
  static const String fileFormat = 'Format';
  static const String downloadAndShare = 'Download & share';
  static const String downloading = 'Working…';
  static const String fetchingSensorData = 'Fetching from server…';
  static const String buildingFile = 'Building file…';
  static const String recordsReady = 'records ready';
  static const String noDataForDates = 'No sensor rows for that date. Try another day.';
  static const String downloadFailed =
      'Download failed. Check internet and try again.';
  static const String refresh = 'Refresh';
  static const String updatedAgo = 'Updated {s} ago';
  static const String autoMode = 'Auto mode';
  static const String justNow = 'just now';

  // Metrics
  static const String metricTemp = 'Temperature';
  static const String metricHumidity = 'Humidity';
  static const String metricSoil = 'Soil Moisture';
  static const String metricRain = 'Rain';
  static const String metricPump = 'Pump';
  static const String metricPh = 'pH Level';
  static const String statusNormal = 'Normal';
  static const String statusLow = 'Low';
  static const String statusHigh = 'High';
  static const String statusCritical = 'Critical';
  static const String raining = 'Raining';
  static const String dry = 'Dry';
  static const String pumpOn = 'ON';
  static const String pumpOff = 'OFF';

  // History
  static const String historyTitle = 'History';
  static const String range24h = '24H';
  static const String range7d = '7D';
  static const String range30d = '30D';
  static const String min = 'Min';
  static const String max = 'Max';
  static const String avg = 'Avg';
  static const String noReadings = 'No readings for this period';
  static const String changeRangeHint = 'Try a different time range or metric.';
  static const String searchDate = 'Jump to date…';

  // Devices
  static const String devicesTitle = 'Devices';
  static const String lastOnline = 'Last online';
  static const String online = 'Online';
  static const String offline = 'Offline';
  static const String reconnect = 'Reconnect';
  static const String firmware = 'Firmware Version';
  static const String battery = 'Battery';
  static const String rawPayload = 'Last Payload (JSON)';
  static const String noDevices = 'No devices yet';
  static const String addFirstDevice = 'Add your first field device to start monitoring.';

  // Notifications
  static const String notificationsTitle = 'Notifications';
  static const String markAllRead = 'Mark all as read';
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
  static const String earlier = 'Earlier';
  static const String allCaughtUp = 'You\'re all caught up';
  static const String noNotifications = 'No alerts right now. We\'ll nudge you when something needs attention.';
  static const String heavyRain = 'Heavy Rain Detected';
  static const String highTempAlert = 'High Temperature Alert';
  static const String lowMoistureAlert = 'Low Soil Moisture';
  static const String pumpEvent = 'Pump Status Changed';

  // Profile / Settings
  static const String profileTitle = 'Profile';
  static const String account = 'Account';
  static const String preferences = 'Preferences';
  static const String about = 'About';
  static const String darkMode = 'Dark Mode';
  static const String language = 'Language';
  static const String logout = 'Logout';
  static const String logoutConfirm = 'Sign out of Nouroj?';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String settingsTitle = 'Settings';
  static const String mqttSettings = 'MQTT Settings';
  static const String advanced = 'Advanced';
  static const String broker = 'Broker';
  static const String port = 'Port';
  static const String topic = 'Topic';
  static const String theme = 'Theme';
  static const String themeLight = 'Light';
  static const String themeDark = 'Dark';
  static const String themeSystem = 'System';
  static const String notifPrefs = 'Notification Preferences';
  static const String prefPump = 'Pump events';
  static const String prefRain = 'Rain alerts';
  static const String prefTemp = 'High Temp';
  static const String prefMoisture = 'Low Moisture';
  static const String version = 'Version';
  static const String licenses = 'Licenses';
  static const String english = 'English';

  // Disease scan (AgriVision AI — in-app website)
  static const String diseaseScanTitle = 'Leaf Disease Scan';
  static const String takePhoto = 'Take Photo';
  static const String chooseGallery = 'Gallery';
  static const String diseaseScanFab = 'Scan Leaf';

  // Generic states
  static const String loading = 'Loading…';
  static const String somethingWrong = 'Something went wrong';
  static const String tryAgain = 'Try again';
  static const String empty = 'Nothing here yet';
}
