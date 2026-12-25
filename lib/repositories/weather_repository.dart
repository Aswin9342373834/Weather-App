import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';

/// Result returned by [WeatherRepository.getWeatherForCity].
class WeatherFetchResult {
  const WeatherFetchResult({this.weather, this.error});

  final WeatherData? weather;
  final WeatherApiException? error;

  bool get hasWeather => weather != null;
  bool get isOfflineFallback => weather != null && weather!.isFromCache;
}

/// Coordinates live API calls, device location, and SharedPreferences caching.
class WeatherRepository {
  WeatherRepository({
    required this.weatherService,
    required this.geocodingService,
    required this.locationService,
    required this.preferences,
  });

  final WeatherService weatherService;
  final GeocodingService geocodingService;
  final LocationService locationService;
  final SharedPreferences preferences;

  static const _cachedWeatherKey = 'cached_weather_v1';
  static const _cachedCityKey = 'cached_city_v1';
  static const _cachedTimestampKey = 'cached_timestamp_v1';

  /// Default fallback city when no cached city exists.
  static const defaultCity = City(
    id: 1259229,
    name: 'Pune',
    latitude: 18.51957,
    longitude: 73.85535,
    country: 'India',
    admin1: 'Maharashtra',
    timezone: 'Asia/Kolkata',
  );

  /// Searches matching cities via [GeocodingService].
  Future<List<City>> searchCities(String query) {
    return geocodingService.searchCities(query);
  }

  /// Requests device coordinates via [LocationService].
  Future<LocationResult> getCurrentLocation() {
    return locationService.getCurrentLocation();
  }

  /// Fetches live weather for [city], falling back to cached weather on failure.
  Future<WeatherFetchResult> getWeatherForCity(City city) async {
    try {
      final weather = await weatherService.fetchWeather(city);
      await _saveCache(city, weather);
      return WeatherFetchResult(weather: weather);
    } on WeatherApiException catch (error) {
      final cached = loadCachedWeather();
      return WeatherFetchResult(weather: cached, error: error);
    }
  }

  /// Returns the last selected [City] from SharedPreferences, if any.
  City? loadLastSelectedCity() {
    final raw = preferences.getString(_cachedCityKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return City.fromJson(decoded);
      }
    } catch (_) {
      // Ignore corrupted cache.
    }
    return null;
  }

  /// Returns the last successful [WeatherData] marked as cached, if any.
  WeatherData? loadCachedWeather() {
    final raw = preferences.getString(_cachedWeatherKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return WeatherData.fromCacheJson(decoded);
      }
    } catch (_) {
      // Ignore corrupted cache.
    }
    return null;
  }

  /// Returns the ISO timestamp of the last successful weather update, if any.
  DateTime? loadLastUpdatedTimestamp() {
    final raw = preferences.getString(_cachedTimestampKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> _saveCache(City city, WeatherData weather) async {
    await Future.wait([
      preferences.setString(_cachedCityKey, jsonEncode(city.toJson())),
      preferences.setString(
        _cachedWeatherKey,
        jsonEncode(weather.toCacheJson()),
      ),
      preferences.setString(
        _cachedTimestampKey,
        weather.fetchedAt.toIso8601String(),
      ),
    ]);
  }
}
