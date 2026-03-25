import '../entities/wash_recommendation_entity.dart';
import '../entities/weather_entity.dart';

class GetWashRecommendationUsecase {
  /// Calculates a recommendation score and message for a given day's weather data.
  /// [weatherList] - list of weather entries for the day (every 3h from OpenWeatherMap)
  /// [rainSensitivityThreshold] - max acceptable rain probability (0.0-1.0)
  /// [windSensitivityThreshold] - max acceptable wind speed (km/h)
  WashRecommendationEntity call({
    required DateTime date,
    required List<WeatherEntity> weatherList,
    double rainSensitivityThreshold = 0.2,
    double windSensitivityThreshold = 30.0,
  }) {
    if (weatherList.isEmpty) {
      return WashRecommendationEntity(
        date: date,
        isRecommended: false,
        score: 0,
        reasons: ['Sin datos meteorológicos disponibles'],
        message: 'Sin datos disponibles',
        level: RecommendationLevel.terrible,
      );
    }

    int score = 100;
    final List<String> reasons = [];

    // Calculate averages and maximums for the day
    final maxRainProb = weatherList.map((w) => w.rainProbability).reduce((a, b) => a > b ? a : b);
    final maxWindSpeed = weatherList.map((w) => w.windSpeed).reduce((a, b) => a > b ? a : b);
    final avgTemp = weatherList.map((w) => w.temperature).reduce((a, b) => a + b) / weatherList.length;
    final hasRain = weatherList.any((w) {
      final c = w.condition.toLowerCase();
      return c == 'rain' || c == 'drizzle';
    });
    final hasThunderstorm = weatherList.any(
      (w) => w.condition.toLowerCase() == 'thunderstorm',
    );

    // Rain probability penalty
    if (maxRainProb >= rainSensitivityThreshold) {
      final penalty = ((maxRainProb - rainSensitivityThreshold) / (1 - rainSensitivityThreshold) * 50).round();
      score -= penalty.clamp(0, 50);
      final pct = (maxRainProb * 100).round();
      reasons.add('Probabilidad de lluvia: $pct%');
    } else {
      reasons.add('Baja probabilidad de lluvia ✓');
    }

    // Wind speed penalty
    if (maxWindSpeed >= windSensitivityThreshold) {
      final penalty = ((maxWindSpeed - windSensitivityThreshold) / windSensitivityThreshold * 30).round();
      score -= penalty.clamp(0, 30);
      reasons.add('Viento fuerte: ${maxWindSpeed.round()} km/h');
    } else {
      reasons.add('Viento adecuado ✓');
    }

    // Temperature penalty
    if (avgTemp < 5.0) {
      score -= 20;
      reasons.add('Temperatura muy baja: ${avgTemp.round()}°C');
    } else {
      reasons.add('Temperatura adecuada: ${avgTemp.round()}°C');
    }

    // Active rain penalty
    if (hasThunderstorm) {
      score -= 40;
      reasons.add('Tormenta eléctrica prevista ⚡');
    } else if (hasRain) {
      score -= 25;
      reasons.add('Lluvia prevista para este día 🌧️');
    }

    score = score.clamp(0, 100);

    final level = _getLevel(score);
    final message = _getMessage(score);
    final isRecommended = score >= 60;

    return WashRecommendationEntity(
      date: date,
      isRecommended: isRecommended,
      score: score,
      reasons: reasons,
      message: message,
      level: level,
    );
  }

  RecommendationLevel _getLevel(int score) {
    if (score >= 80) return RecommendationLevel.excellent;
    if (score >= 60) return RecommendationLevel.good;
    if (score >= 40) return RecommendationLevel.acceptable;
    if (score >= 20) return RecommendationLevel.poor;
    return RecommendationLevel.terrible;
  }

  String _getMessage(int score) {
    if (score >= 80) return '¡Perfecto para lavar tu coche! 🚗✨';
    if (score >= 60) return 'Buen día para lavar tu coche 👍';
    if (score >= 40) return 'Condiciones aceptables, pero con precaución ⚠️';
    if (score >= 20) return 'No recomendable hoy 🌧️';
    return 'Definitivamente NO laves tu coche hoy 🌊';
  }
}
