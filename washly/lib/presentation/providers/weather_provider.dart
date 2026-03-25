import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/services/notification_service.dart';
import '../../domain/entities/wash_recommendation_entity.dart';
import '../../domain/entities/weather_entity.dart';
import '../../domain/usecases/get_wash_recommendation_usecase.dart';
import '../../domain/usecases/get_weather_forecast_usecase.dart';
import 'settings_provider.dart';

enum WeatherLoadingState { idle, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  final GetWeatherForecastUsecase _forecastUsecase;
  final GetWashRecommendationUsecase _recommendationUsecase;
  final SettingsProvider _settingsProvider;

  WeatherLoadingState _state = WeatherLoadingState.idle;
  String _errorMessage = '';
  String _cityName = '';
  List<WeatherEntity> _forecast = [];
  Map<DateTime, WashRecommendationEntity> _recommendations = {};

  WeatherLoadingState get state => _state;
  String get errorMessage => _errorMessage;
  String get cityName => _cityName;
  List<WeatherEntity> get forecast => _forecast;
  Map<DateTime, WashRecommendationEntity> get recommendations => _recommendations;

  WeatherProvider(
    this._forecastUsecase,
    this._recommendationUsecase,
    this._settingsProvider,
  );

  /// Get the recommendation for today
  WashRecommendationEntity? get todayRecommendation {
    final today = DateTime.now();
    final key = DateTime(today.year, today.month, today.day);
    return _recommendations[key];
  }

  /// Get weather entries for a specific day
  List<WeatherEntity> getWeatherForDay(DateTime day) {
    return _forecast.where((w) {
      return w.dateTime.year == day.year &&
          w.dateTime.month == day.month &&
          w.dateTime.day == day.day;
    }).toList();
  }

  /// Get recommendation for a specific day
  WashRecommendationEntity? getRecommendationForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _recommendations[key];
  }

  Future<void> loadWeatherByLocation() async {
    _setState(WeatherLoadingState.loading);
    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // Try to use saved location or city
          await _loadFromSavedSettings();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        await _loadFromSavedSettings();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );

      // Save location to settings
      await _settingsProvider.setLocation(
        position.latitude,
        position.longitude,
      );

      final weatherList = await _forecastUsecase.callByCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      _processForecast(
        weatherList,
        _settingsProvider.city.isNotEmpty ? _settingsProvider.city : 'Mi ubicación',
      );
    } catch (e) {
      await _loadFromSavedSettings();
    }
  }

  Future<void> loadWeatherByCity(String city) async {
    _setState(WeatherLoadingState.loading);
    try {
      final weatherList = await _forecastUsecase.callByCity(city: city);
      await _settingsProvider.setCity(city);
      _processForecast(weatherList, city);
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> _loadFromSavedSettings() async {
    try {
      if (_settingsProvider.latitude != null && _settingsProvider.longitude != null) {
        final weatherList = await _forecastUsecase.callByCoordinates(
          latitude: _settingsProvider.latitude!,
          longitude: _settingsProvider.longitude!,
        );
        _processForecast(
          weatherList,
          _settingsProvider.city.isNotEmpty ? _settingsProvider.city : 'Mi ubicación',
        );
      } else if (_settingsProvider.city.isNotEmpty) {
        final weatherList = await _forecastUsecase.callByCity(city: _settingsProvider.city);
        _processForecast(weatherList, _settingsProvider.city);
      } else {
        _setError('No se pudo obtener la ubicación. Por favor, configura una ciudad en Ajustes.');
      }
    } catch (e) {
      _setError(e.toString());
    }
  }

  void _processForecast(List<WeatherEntity> weatherList, String city) {
    _forecast = weatherList;
    _cityName = city;
    _recommendations = {};

    // Group weather by day and compute recommendations
    final Map<DateTime, List<WeatherEntity>> byDay = {};
    for (final w in weatherList) {
      final key = DateTime(w.dateTime.year, w.dateTime.month, w.dateTime.day);
      byDay.putIfAbsent(key, () => []).add(w);
    }

    for (final entry in byDay.entries) {
      final recommendation = _recommendationUsecase.call(
        date: entry.key,
        weatherList: entry.value,
        rainSensitivityThreshold: _settingsProvider.rainThreshold,
        windSensitivityThreshold: _settingsProvider.windThreshold,
      );
      _recommendations[entry.key] = recommendation;
    }

    // Trigger notifications based on today's recommendation
    if (_settingsProvider.notificationsEnabled) {
      _maybeNotify();
    }

    _setState(WeatherLoadingState.loaded);
  }

  /// Sends a notification if today is a recommended day to wash the car.
  void _maybeNotify() {
    final recommendation = todayRecommendation;
    if (recommendation == null) return;
    if (recommendation.isRecommended) {
      NotificationService().showGoodDayNotification();
    }
  }

  void _setState(WeatherLoadingState state) {
    _state = state;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message.replaceAll('Exception: ', '');
    _state = WeatherLoadingState.error;
    notifyListeners();
  }

  Future<void> refresh() async {
    await loadWeatherByLocation();
  }
}
