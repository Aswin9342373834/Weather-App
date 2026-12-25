import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/repositories/weather_repository.dart';
import 'package:weather_app/services/geocoding_service.dart';
import 'package:weather_app/services/location_service.dart';
import 'package:weather_app/services/weather_service.dart';

class FakeLocationAdapter implements LocationPlatformAdapter {
  FakeLocationAdapter({
    this.serviceEnabled = true,
    this.initialPermission = LocationPermission.denied,
    this.requestedPermission = LocationPermission.denied,
    this.position,
  });

  final bool serviceEnabled;
  final LocationPermission initialPermission;
  final LocationPermission requestedPermission;
  final Position? position;
  int requestCount = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => initialPermission;

  @override
  Future<LocationPermission> requestPermission() async {
    requestCount++;
    return requestedPermission;
  }

  @override
  Future<Position> getCurrentPosition() async {
    return position ??
        Position(
          longitude: 73.85535,
          latitude: 18.51957,
          timestamp: DateTime(2026, 12, 7),
          accuracy: 10,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );
  }
}

void main() {
  group('GeocodingService', () {
    test('empty city search returns empty list without calling API', () async {
      var called = false;
      final client = MockClient((_) async {
        called = true;
        return http.Response('{}', 200);
      });
      final service = GeocodingService(client: client);

      final result = await service.searchCities('   ');

      expect(result, isEmpty);
      expect(called, isFalse);
    });

    test(
      'city not found response without results key returns empty list',
      () async {
        final notFoundJson = File('sample_responses/geocoding_not_found.json')
            .readAsStringSync();
        final client = MockClient(
          (_) async => http.Response(notFoundJson, 200),
        );
        final service = GeocodingService(client: client);

        final result = await service.searchCities('Atlantis');

        expect(result, isEmpty);
      },
    );
  });

  group('WeatherService error handling', () {
    const city = WeatherRepository.defaultCity;

    test('throws timeout exception when request times out', () async {
      final client = MockClient((_) async {
        throw TimeoutException('Timed out');
      });
      final service = WeatherService(client: client);

      expect(
        () => service.fetchWeather(city),
        throwsA(
          isA<WeatherApiException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.timeout,
          ),
        ),
      );
    });

    test('throws network exception on SocketException', () async {
      final client = MockClient((_) async {
        throw const SocketException('No internet');
      });
      final service = WeatherService(client: client);

      expect(
        () => service.fetchWeather(city),
        throwsA(
          isA<WeatherApiException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.network,
          ),
        ),
      );
    });
  });

  group('WeatherRepository caching', () {
    test(
      'returns cached weather when offline after a successful fetch',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final sampleForecast = File('sample_responses/forecast_pune.json')
            .readAsStringSync();

        var isOffline = false;
        final client = MockClient((_) async {
          if (isOffline) {
            throw const SocketException('Offline');
          }
          return http.Response(sampleForecast, 200);
        });

        final repo = WeatherRepository(
          weatherService: WeatherService(client: client),
          geocodingService: GeocodingService(client: client),
          locationService: LocationService(adapter: FakeLocationAdapter()),
          preferences: prefs,
        );

        final liveResult = await repo.getWeatherForCity(
          WeatherRepository.defaultCity,
        );
        expect(liveResult.hasWeather, isTrue);
        expect(liveResult.weather!.isFromCache, isFalse);

        isOffline = true;
        final offlineResult = await repo.getWeatherForCity(
          WeatherRepository.defaultCity,
        );
        expect(offlineResult.hasWeather, isTrue);
        expect(offlineResult.isOfflineFallback, isTrue);
        expect(offlineResult.weather!.city.name, 'Pune');
        expect(offlineResult.error?.type, WeatherErrorType.network);
      },
    );
  });

  group('LocationService permissions', () {
    test('handles denied permission politely', () async {
      final adapter = FakeLocationAdapter(
        initialPermission: LocationPermission.denied,
        requestedPermission: LocationPermission.denied,
      );
      final service = LocationService(adapter: adapter);

      final result = await service.getCurrentLocation();

      expect(result.isSuccess, isFalse);
      expect(result.status, LocationStatus.denied);
      expect(adapter.requestCount, 1);
    });

    test('does not repeatedly request permanently denied permission', () async {
      final adapter = FakeLocationAdapter(
        initialPermission: LocationPermission.deniedForever,
      );
      final service = LocationService(adapter: adapter);

      final result = await service.getCurrentLocation();

      expect(result.isSuccess, isFalse);
      expect(result.status, LocationStatus.deniedForever);
      expect(adapter.requestCount, 0);
    });
  });
}
