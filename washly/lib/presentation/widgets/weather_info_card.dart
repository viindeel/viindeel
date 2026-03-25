import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/weather_entity.dart';

class WeatherInfoCard extends StatelessWidget {
  final List<WeatherEntity> weatherList;

  const WeatherInfoCard({super.key, required this.weatherList});

  @override
  Widget build(BuildContext context) {
    if (weatherList.isEmpty) return const SizedBox.shrink();

    // Use first entry for main display, show averages
    final first = weatherList.first;
    final avgTemp =
        weatherList.map((w) => w.temperature).reduce((a, b) => a + b) / weatherList.length;
    final maxRain =
        weatherList.map((w) => w.rainProbability).reduce((a, b) => a > b ? a : b);
    final avgHumidity =
        weatherList.map((w) => w.humidity).reduce((a, b) => a + b) / weatherList.length;
    final maxWind =
        weatherList.map((w) => w.windSpeed).reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${avgTemp.round()}°C',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      first.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
                Image.network(
                  'https://openweathermap.org/img/wn/${first.iconCode}@2x.png',
                  width: 64,
                  height: 64,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.wb_cloudy,
                    size: 64,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildWeatherStat(
                  context,
                  Icons.water_drop,
                  '${(maxRain * 100).round()}%',
                  'Lluvia',
                  maxRain > 0.3 ? AppTheme.warningRed : AppTheme.primaryGreen,
                ),
                _buildWeatherStat(
                  context,
                  Icons.air,
                  '${maxWind.round()} km/h',
                  'Viento',
                  maxWind > 30 ? AppTheme.warningRed : AppTheme.primaryGreen,
                ),
                _buildWeatherStat(
                  context,
                  Icons.water,
                  '${avgHumidity.round()}%',
                  'Humedad',
                  Colors.blue,
                ),
                _buildWeatherStat(
                  context,
                  Icons.thermostat,
                  '${first.feelsLike.round()}°C',
                  'Sensación',
                  Colors.orange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherStat(
    BuildContext context,
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
        ),
      ],
    );
  }
}
