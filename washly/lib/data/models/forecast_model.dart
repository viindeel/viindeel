import 'weather_model.dart';

class ForecastModel {
  final String cityName;
  final String countryCode;
  final double latitude;
  final double longitude;
  final List<WeatherModel> weatherList;

  const ForecastModel({
    required this.cityName,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.weatherList,
  });

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    final city = json['city'] as Map<String, dynamic>;
    final coord = city['coord'] as Map<String, dynamic>;
    final list = json['list'] as List<dynamic>;

    return ForecastModel(
      cityName: city['name'] as String,
      countryCode: city['country'] as String,
      latitude: (coord['lat'] as num).toDouble(),
      longitude: (coord['lon'] as num).toDouble(),
      weatherList: list
          .map((item) => WeatherModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
