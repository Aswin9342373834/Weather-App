import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/weather.dart';

/// Categorized error types for Open-Meteo API requests.
enum WeatherErrorType { network, timeout, server, parsing, notFound }

/// Typed exception thrown by [WeatherService] and [GeocodingService].
class WeatherApiException implements Exception {
  const WeatherApiException({
    required this.type,
    required this.message,
    this.statusCode,
  });

  final WeatherErrorType type;
  final String message;
  final int? statusCode;

  @override
  String toString() => 'WeatherApiException($type): $message';
}

/// Fetches current weather and 5-day forecast from Open-Meteo.
class WeatherService {
  WeatherService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  /// Requests current weather and 5-day daily forecast for [city].
  Future<WeatherData> fetchWeather(City city) async {
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'latitude': city.latitude.toString(),
        'longitude': city.longitude.toString(),
        'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
        'timezone': 'auto',
        'forecast_days': '5',
      },
    );

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const WeatherApiException(
        type: WeatherErrorType.timeout,
        message: 'Weather request timed out. Please check your connection and try again.',
      );
    } on SocketException {
      throw const WeatherApiException(
        type: WeatherErrorType.network,
        message: 'No internet connection. Showing offline data if available.',
      );
    } on http.ClientException {
      throw const WeatherApiException(
        type: WeatherErrorType.network,
        message: 'Unable to reach the weather service. Please check your connection.',
      );
    }

    if (response.statusCode != 200) {
      throw WeatherApiException(
        type: WeatherErrorType.server,
        statusCode: response.statusCode,
        message: 'Weather service returned error (${response.statusCode}).',
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected JSON object');
      }
      return WeatherData.fromOpenMeteoJson(decoded, city);
    } on FormatException {
      throw const WeatherApiException(
        type: WeatherErrorType.parsing,
        message: 'Received unexpected weather data format.',
      );
    }
  }
}
