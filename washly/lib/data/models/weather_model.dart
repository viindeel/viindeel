import '../../domain/entities/weather_entity.dart';

class WeatherModel extends WeatherEntity {
  const WeatherModel({
    required super.dateTime,
    required super.temperature,
    required super.feelsLike,
    required super.humidity,
    required super.windSpeed,
    required super.rainProbability,
    super.rainVolume,
    required super.description,
    required super.iconCode,
    required super.condition,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weather = (json['weather'] as List<dynamic>).first as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final rain = json['rain'] as Map<String, dynamic>?;

    // Wind speed from API is in m/s, convert to km/h
    final windSpeedMs = (wind['speed'] as num?)?.toDouble() ?? 0.0;
    final windSpeedKmh = windSpeedMs * 3.6;

    return WeatherModel(
      dateTime: DateTime.fromMillisecondsSinceEpoch((json['dt'] as int) * 1000),
      temperature: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      humidity: (main['humidity'] as num).toDouble(),
      windSpeed: windSpeedKmh,
      rainProbability: (json['pop'] as num?)?.toDouble() ?? 0.0,
      rainVolume: (rain?['3h'] as num?)?.toDouble(),
      description: weather['description'] as String,
      iconCode: weather['icon'] as String,
      condition: weather['main'] as String,
    );
  }
}
