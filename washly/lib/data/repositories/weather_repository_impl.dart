import '../../domain/entities/weather_entity.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_remote_datasource.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDatasource _datasource;

  WeatherRepositoryImpl(this._datasource);

  @override
  Future<List<WeatherEntity>> getForecast({
    required double latitude,
    required double longitude,
  }) async {
    final forecast = await _datasource.getForecastByCoordinates(
      latitude: latitude,
      longitude: longitude,
    );
    return forecast.weatherList;
  }

  @override
  Future<List<WeatherEntity>> getForecastByCity({required String city}) async {
    final forecast = await _datasource.getForecastByCity(city: city);
    return forecast.weatherList;
  }
}
