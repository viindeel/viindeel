class AppConstants {
  static const String appName = 'Washly';
  static const String appVersion = '1.0.0';

  // Sensitivity thresholds
  static const Map<String, double> rainSensitivityThresholds = {
    'low': 0.4,
    'medium': 0.2,
    'high': 0.1,
  };

  static const Map<String, double> windSensitivityThresholds = {
    'low': 50.0,
    'medium': 30.0,
    'high': 20.0,
  };

  // Recommendation score threshold
  static const int recommendationThreshold = 60;

  // SharedPreferences keys
  static const String prefCity = 'city';
  static const String prefRainSensitivity = 'rain_sensitivity';
  static const String prefWindSensitivity = 'wind_sensitivity';
  static const String prefNotificationsEnabled = 'notifications_enabled';
  static const String prefDarkMode = 'dark_mode';
  static const String prefLatitude = 'latitude';
  static const String prefLongitude = 'longitude';
}
