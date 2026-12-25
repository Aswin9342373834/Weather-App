import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import 'weather_service.dart';

/// Searches for cities using the Open-Meteo Geocoding API.
class GeocodingService {
  GeocodingService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  static const _baseUrl = 'https://geocoding-api.open-meteo.com/v1/search';

  /// Searches for cities matching [query].
  ///
  /// Returns an empty list immediately for blank queries without calling the API.
  Future<List<City>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const [];
    }

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'name': trimmed,
        'count': '5',
        'language': 'en',
        'format': 'json',
      },
    );

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const WeatherApiException(
        type: WeatherErrorType.timeout,
        message: 'City search timed out. Please try again.',
      );
    } on SocketException {
      throw const WeatherApiException(
        type: WeatherErrorType.network,
        message: 'No internet connection. Please check your network.',
      );
    } on http.ClientException {
      throw const WeatherApiException(
        type: WeatherErrorType.network,
        message: 'Unable to reach city search service.',
      );
    }

    if (response.statusCode != 200) {
      throw WeatherApiException(
        type: WeatherErrorType.server,
        statusCode: response.statusCode,
        message: 'City search failed with status ${response.statusCode}.',
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected JSON object');
      }
      return City.parseGeocodingResponse(decoded);
    } on FormatException {
      throw const WeatherApiException(
        type: WeatherErrorType.parsing,
        message: 'Received unexpected city search response.',
      );
    }
  }
}
