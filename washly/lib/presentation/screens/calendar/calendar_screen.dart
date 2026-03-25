import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/wash_recommendation_entity.dart';
import '../../providers/wash_history_provider.dart';
import '../../providers/weather_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer2<WeatherProvider, WashHistoryProvider>(
        builder: (context, weatherProvider, historyProvider, _) {
          return Column(
            children: [
              _buildCalendar(weatherProvider, historyProvider),
              const Divider(height: 1),
              if (_selectedDay != null)
                Expanded(
                  child: _buildDayDetails(context, weatherProvider, historyProvider),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCalendar(WeatherProvider weatherProvider, WashHistoryProvider historyProvider) {
    return TableCalendar(
      firstDay: DateTime.now().subtract(const Duration(days: 365)),
      lastDay: DateTime.now().add(const Duration(days: 30)),
      focusedDay: _focusedDay,
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      calendarFormat: CalendarFormat.month,
      startingDayOfWeek: StartingDayOfWeek.monday,
      locale: 'es_ES',
      onDaySelected: (selectedDay, focusedDay) {
        setState(() {
          _selectedDay = selectedDay;
          _focusedDay = focusedDay;
        });
      },
      onPageChanged: (focusedDay) {
        setState(() => _focusedDay = focusedDay);
      },
      calendarStyle: CalendarStyle(
        outsideDaysVisible: false,
        todayDecoration: BoxDecoration(
          color: AppTheme.primaryGreen.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
        selectedDecoration: const BoxDecoration(
          color: AppTheme.primaryGreen,
          shape: BoxShape.circle,
        ),
        markerDecoration: const BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
        ),
      ),
      headerStyle: const HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        titleTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      calendarBuilders: CalendarBuilders(
        defaultBuilder: (context, day, focusedDay) {
          return _buildDayCell(context, day, weatherProvider, historyProvider, false, false);
        },
        todayBuilder: (context, day, focusedDay) {
          return _buildDayCell(context, day, weatherProvider, historyProvider, true, false);
        },
        selectedBuilder: (context, day, focusedDay) {
          return _buildDayCell(context, day, weatherProvider, historyProvider, false, true);
        },
      ),
    );
  }

  Widget _buildDayCell(
    BuildContext context,
    DateTime day,
    WeatherProvider weatherProvider,
    WashHistoryProvider historyProvider,
    bool isToday,
    bool isSelected,
  ) {
    final dayOnly = DateTime(day.year, day.month, day.day);
    final recommendation = weatherProvider.getRecommendationForDay(dayOnly);
    final hasWash = historyProvider.hasWashOnDay(dayOnly);

    Color? bgColor;
    Color textColor = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;

    if (isSelected) {
      bgColor = AppTheme.primaryGreen;
      textColor = Colors.white;
    } else if (recommendation != null) {
      bgColor = recommendation.isRecommended
          ? AppTheme.primaryGreen.withOpacity(0.15)
          : AppTheme.warningRed.withOpacity(0.15);
    } else if (isToday) {
      bgColor = AppTheme.primaryGreen.withOpacity(0.3);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: isToday && !isSelected
            ? Border.all(color: AppTheme.primaryGreen, width: 2)
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            '${day.day}',
            style: TextStyle(
              color: textColor,
              fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (hasWash)
            Positioned(
              bottom: 2,
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayDetails(
    BuildContext context,
    WeatherProvider weatherProvider,
    WashHistoryProvider historyProvider,
  ) {
    final dayOnly = DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day);
    final recommendation = weatherProvider.getRecommendationForDay(dayOnly);
    final dayWeather = weatherProvider.getWeatherForDay(dayOnly);
    final hasWash = historyProvider.hasWashOnDay(dayOnly);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppDateUtils.formatDateLong(_selectedDay!),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),

          // Wash indicator
          if (hasWash)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_car_wash, color: Colors.blue, size: 16),
                  SizedBox(width: 4),
                  Text('Lavado registrado', style: TextStyle(color: Colors.blue)),
                ],
              ),
            ),

          if (recommendation != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: recommendation.isRecommended
                    ? AppTheme.primaryGreen.withOpacity(0.1)
                    : AppTheme.warningRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: recommendation.isRecommended
                      ? AppTheme.primaryGreen
                      : AppTheme.warningRed,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        recommendation.isRecommended ? Icons.check_circle : Icons.cancel,
                        color: recommendation.isRecommended
                            ? AppTheme.primaryGreen
                            : AppTheme.warningRed,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          recommendation.message,
                          style: TextStyle(
                            color: recommendation.isRecommended
                                ? AppTheme.primaryGreen
                                : AppTheme.warningRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: recommendation.isRecommended
                              ? AppTheme.primaryGreen
                              : AppTheme.warningRed,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${recommendation.score}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...recommendation.reasons.map(
                    (r) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          const Icon(Icons.circle, size: 6, color: Colors.grey),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(r, style: Theme.of(context).textTheme.bodySmall),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (dayOnly.isAfter(DateTime.now().add(const Duration(days: 5)))) ...[
            const SizedBox(height: 12),
            const Text(
              'No hay datos de pronóstico para este día.\nEl pronóstico solo está disponible para los próximos 5 días.',
              style: TextStyle(color: Colors.grey),
            ),
          ],

          // Weather details for this day
          if (dayWeather.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Detalles meteorológicos',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ...dayWeather.map((w) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Text(
                      '${w.dateTime.hour.toString().padLeft(2, '0')}:00',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    title: Text(w.description),
                    subtitle: Text(
                      'Lluvia: ${(w.rainProbability * 100).round()}% • Viento: ${w.windSpeed.round()} km/h',
                    ),
                    trailing: Text(
                      '${w.temperature.round()}°C',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )),
          ],
        ],
      ),
    );
  }
}
