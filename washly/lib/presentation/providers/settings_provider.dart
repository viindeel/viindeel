import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class SettingsProvider extends ChangeNotifier {
  String _city = '';
  String _rainSensitivity = 'medium';
  String _windSensitivity = 'medium';
  bool _notificationsEnabled = true;
  bool _darkMode = false;
  double? _latitude;
  double? _longitude;

  String get city => _city;
  String get rainSensitivity => _rainSensitivity;
  String get windSensitivity => _windSensitivity;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get darkMode => _darkMode;
  double? get latitude => _latitude;
  double? get longitude => _longitude;

  double get rainThreshold =>
      AppConstants.rainSensitivityThresholds[_rainSensitivity] ?? 0.2;

  double get windThreshold =>
      AppConstants.windSensitivityThresholds[_windSensitivity] ?? 30.0;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _city = prefs.getString(AppConstants.prefCity) ?? '';
    _rainSensitivity = prefs.getString(AppConstants.prefRainSensitivity) ?? 'medium';
    _windSensitivity = prefs.getString(AppConstants.prefWindSensitivity) ?? 'medium';
    _notificationsEnabled = prefs.getBool(AppConstants.prefNotificationsEnabled) ?? true;
    _darkMode = prefs.getBool(AppConstants.prefDarkMode) ?? false;
    _latitude = prefs.getDouble(AppConstants.prefLatitude);
    _longitude = prefs.getDouble(AppConstants.prefLongitude);
    notifyListeners();
  }

  Future<void> setCity(String city) async {
    _city = city;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefCity, city);
    notifyListeners();
  }

  Future<void> setLocation(double lat, double lon, {String? cityName}) async {
    _latitude = lat;
    _longitude = lon;
    if (cityName != null) _city = cityName;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(AppConstants.prefLatitude, lat);
    await prefs.setDouble(AppConstants.prefLongitude, lon);
    if (cityName != null) await prefs.setString(AppConstants.prefCity, cityName);
    notifyListeners();
  }

  Future<void> setRainSensitivity(String value) async {
    _rainSensitivity = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefRainSensitivity, value);
    notifyListeners();
  }

  Future<void> setWindSensitivity(String value) async {
    _windSensitivity = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefWindSensitivity, value);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefNotificationsEnabled, value);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefDarkMode, value);
    notifyListeners();
  }
}
