/// Represents weather data for a specific point in time
class WeatherEntity {
  final DateTime dateTime;
  final double temperature;
  final double feelsLike;
  final double humidity; // 0-100
  final double windSpeed; // km/h
  final double rainProbability; // 0.0 - 1.0
  final double? rainVolume; // mm in 3h
  final String description;
  final String iconCode;
  final String condition; // main condition group: Rain, Clear, Clouds, etc.

  const WeatherEntity({
    required this.dateTime,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.rainProbability,
    this.rainVolume,
    required this.description,
    required this.iconCode,
    required this.condition,
  });
}
