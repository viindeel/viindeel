import '../entities/weather_entity.dart';
import '../repositories/weather_repository.dart';

class GetWeatherForecastUsecase {
  final WeatherRepository _repository;

  GetWeatherForecastUsecase(this._repository);

  Future<List<WeatherEntity>> callByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    return _repository.getForecast(latitude: latitude, longitude: longitude);
  }

  Future<List<WeatherEntity>> callByCity({required String city}) async {
    return _repository.getForecastByCity(city: city);
  }
}
