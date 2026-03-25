import '../entities/weather_entity.dart';

abstract class WeatherRepository {
  Future<List<WeatherEntity>> getForecast({
    required double latitude,
    required double longitude,
  });

  Future<List<WeatherEntity>> getForecastByCity({
    required String city,
  });
}
