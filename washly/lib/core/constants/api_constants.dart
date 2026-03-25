class ApiConstants {
  static const String openWeatherBaseUrl = 'https://api.openweathermap.org/data/2.5';

  /// API key for OpenWeatherMap. Replace this placeholder with your own free key from
  /// https://openweathermap.org/api before running the app.
  ///
  /// For production builds, inject via --dart-define:
  ///   flutter run --dart-define=OWM_API_KEY=your_key_here
  static const String apiKey = String.fromEnvironment('OWM_API_KEY', defaultValue: 'YOUR_API_KEY');

  static const int forecastDays = 7;
  static const String units = 'metric'; // Celsius
  static const String lang = 'es'; // Spanish
}
