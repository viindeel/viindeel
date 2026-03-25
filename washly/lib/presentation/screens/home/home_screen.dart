import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../providers/wash_history_provider.dart';
import '../../providers/weather_provider.dart';
import '../../widgets/recommendation_card.dart';
import '../../widgets/weather_info_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.local_car_wash, color: AppTheme.primaryGreen),
            SizedBox(width: 8),
            Text(
              'Washly',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          Consumer<WeatherProvider>(
            builder: (_, provider, __) => IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: provider.state == WeatherLoadingState.loading
                  ? null
                  : () => provider.refresh(),
              tooltip: 'Actualizar',
            ),
          ),
        ],
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, _) {
          if (weatherProvider.state == WeatherLoadingState.loading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppTheme.primaryGreen),
                  SizedBox(height: 16),
                  Text('Obteniendo el pronóstico...'),
                ],
              ),
            );
          }

          if (weatherProvider.state == WeatherLoadingState.error) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      weatherProvider.errorMessage,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => weatherProvider.refresh(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return _buildContent(context, weatherProvider);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, WeatherProvider weatherProvider) {
    final recommendation = weatherProvider.todayRecommendation;
    final todayWeather = weatherProvider.getWeatherForDay(DateTime.now());

    return RefreshIndicator(
      onRefresh: () => weatherProvider.refresh(),
      color: AppTheme.primaryGreen,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Location header
            if (weatherProvider.cityName.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: AppTheme.primaryGreen),
                  const SizedBox(width: 4),
                  Text(
                    weatherProvider.cityName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '• ${AppDateUtils.formatDate(DateTime.now())}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
            const SizedBox(height: 16),

            // Today's recommendation
            if (recommendation != null)
              RecommendationCard(recommendation: recommendation)
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Icon(Icons.info_outline, size: 48, color: Colors.grey),
                      const SizedBox(height: 8),
                      Text(
                        'Sin pronóstico disponible para hoy',
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // Last wash info
            Consumer<WashHistoryProvider>(
              builder: (_, histProvider, __) {
                final lastWash = histProvider.stats['lastWash'];
                if (lastWash == null) return const SizedBox.shrink();
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppTheme.primaryGreen,
                      child: Icon(Icons.local_car_wash, color: Colors.white, size: 20),
                    ),
                    title: const Text('Último lavado'),
                    subtitle: Text(AppDateUtils.relativeDate(lastWash.date)),
                    trailing: Text(
                      '${AppDateUtils.daysBetween(lastWash.date, DateTime.now())} días',
                      style: const TextStyle(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // Today's weather details
            if (todayWeather.isNotEmpty) ...[
              Text(
                'Condiciones de hoy',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              WeatherInfoCard(weatherList: todayWeather),
            ],

            const SizedBox(height: 16),

            // Next days quick overview
            if (weatherProvider.recommendations.isNotEmpty) ...[
              Text(
                'Próximos días',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              _buildNextDaysOverview(context, weatherProvider),
            ],

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildNextDaysOverview(BuildContext context, WeatherProvider provider) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextDays = provider.recommendations.entries
        .where((e) => e.key.isAfter(today))
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    if (nextDays.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: nextDays.length.clamp(0, ApiConstants.forecastDays),
        itemBuilder: (context, index) {
          final entry = nextDays[index];
          final rec = entry.value;
          final isGood = rec.isRecommended;

          return Container(
            width: 80,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: isGood
                  ? AppTheme.primaryGreen.withOpacity(0.1)
                  : AppTheme.warningRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isGood ? AppTheme.primaryGreen : AppTheme.warningRed,
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppDateUtils.formatShortDate(entry.key),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Icon(
                  isGood ? Icons.check_circle : Icons.cancel,
                  color: isGood ? AppTheme.primaryGreen : AppTheme.warningRed,
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  '${rec.score}',
                  style: TextStyle(
                    color: isGood ? AppTheme.primaryGreen : AppTheme.warningRed,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
