import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../models/forecast_model.dart';

class WeatherRemoteDatasource {
  final http.Client _client;

  WeatherRemoteDatasource({http.Client? client}) : _client = client ?? http.Client();

  Future<ForecastModel> getForecastByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.openWeatherBaseUrl}/forecast'
      '?lat=$latitude&lon=$longitude'
      '&appid=${ApiConstants.apiKey}'
      '&units=${ApiConstants.units}'
      '&lang=${ApiConstants.lang}'
      '&cnt=40',
    );

    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return ForecastModel.fromJson(json);
    } else if (response.statusCode == 401) {
      throw Exception('API key inválida. Por favor, configura tu clave de OpenWeatherMap.');
    } else if (response.statusCode == 404) {
      throw Exception('Ubicación no encontrada.');
    } else {
      throw Exception('Error al obtener el pronóstico: ${response.statusCode}');
    }
  }

  Future<ForecastModel> getForecastByCity({required String city}) async {
    final uri = Uri.parse(
      '${ApiConstants.openWeatherBaseUrl}/forecast'
      '?q=${Uri.encodeComponent(city)}'
      '&appid=${ApiConstants.apiKey}'
      '&units=${ApiConstants.units}'
      '&lang=${ApiConstants.lang}'
      '&cnt=40',
    );

    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return ForecastModel.fromJson(json);
    } else if (response.statusCode == 401) {
      throw Exception('API key inválida. Por favor, configura tu clave de OpenWeatherMap.');
    } else if (response.statusCode == 404) {
      throw Exception('Ciudad "$city" no encontrada.');
    } else {
      throw Exception('Error al obtener el pronóstico: ${response.statusCode}');
    }
  }
}
