import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/services/notification_service.dart';
import 'data/datasources/wash_history_local_datasource.dart';
import 'data/datasources/weather_remote_datasource.dart';
import 'data/repositories/wash_history_repository_impl.dart';
import 'data/repositories/weather_repository_impl.dart';
import 'domain/usecases/get_wash_recommendation_usecase.dart';
import 'domain/usecases/get_weather_forecast_usecase.dart';
import 'domain/usecases/wash_history_usecase.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/wash_history_provider.dart';
import 'presentation/providers/weather_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification service
  await NotificationService().init();

  // Initialize datasources
  final weatherRemoteDatasource = WeatherRemoteDatasource();
  final washHistoryLocalDatasource = WashHistoryLocalDatasource();
  await washHistoryLocalDatasource.init();

  // Initialize repositories
  final weatherRepository = WeatherRepositoryImpl(weatherRemoteDatasource);
  final washHistoryRepository = WashHistoryRepositoryImpl(washHistoryLocalDatasource);

  // Initialize use cases
  final getWeatherForecastUsecase = GetWeatherForecastUsecase(weatherRepository);
  final getWashRecommendationUsecase = GetWashRecommendationUsecase();
  final washHistoryUsecase = WashHistoryUsecase(washHistoryRepository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsProvider()..init(),
        ),
        ChangeNotifierProvider(
          create: (context) => WeatherProvider(
            getWeatherForecastUsecase,
            getWashRecommendationUsecase,
            context.read<SettingsProvider>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => WashHistoryProvider(washHistoryUsecase),
        ),
      ],
      child: const WashlyApp(),
    ),
  );
}
