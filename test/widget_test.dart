import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/repositories/weather_repository.dart';
import 'package:weather_app/services/geocoding_service.dart';
import 'package:weather_app/services/location_service.dart';
import 'package:weather_app/services/weather_service.dart';
import 'package:weather_app/widgets/weather_loading.dart';

import 'services_and_repository_test.dart';

void main() {
  late String sampleForecast;

  setUpAll(() {
    sampleForecast = File('sample_responses/forecast_pune.json')
        .readAsStringSync();
  });

  Future<WeatherRepository> createRepo({
    required http.Client client,
    LocationPlatformAdapter? locationAdapter,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return WeatherRepository(
      weatherService: WeatherService(client: client),
      geocodingService: GeocodingService(client: client),
      locationService: LocationService(
        adapter: locationAdapter ?? FakeLocationAdapter(),
      ),
      preferences: prefs,
    );
  }

  testWidgets('displays loading indicator while fetching weather', (
    tester,
  ) async {
    final completer = Completer<http.Response>();
    final client = MockClient((_) => completer.future);
    final repo = await createRepo(client: client);

    await tester.pumpWidget(WeatherApp(repository: repo));
    await tester.pump();

    expect(find.byType(WeatherLoading), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(http.Response(sampleForecast, 200));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'displays current weather, Celsius & km/h units, and 5-day forecast',
    (tester) async {
      final client = MockClient(
        (_) async => http.Response(sampleForecast, 200),
      );
      final repo = await createRepo(client: client);

      await tester.pumpWidget(WeatherApp(repository: repo));
      await tester.pumpAndSettle();

      expect(find.text('Pune'), findsOneWidget);
      expect(find.text('Maharashtra, India'), findsOneWidget);
      expect(find.text('27.4°C'), findsOneWidget);
      expect(find.text('Partly cloudy'), findsNWidgets(2));
      expect(find.text('9.7 km/h'), findsOneWidget);
      expect(find.text('5-Day Forecast'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('30°C'), findsOneWidget);
      expect(find.text('14°C'), findsOneWidget);
    },
  );

  testWidgets('displays error screen with Retry button and recovers on retry', (
    tester,
  ) async {
    var shouldFail = true;
    final client = MockClient((_) async {
      if (shouldFail) {
        throw const SocketException('No internet');
      }
      return http.Response(sampleForecast, 200);
    });
    final repo = await createRepo(client: client);

    await tester.pumpWidget(WeatherApp(repository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Unable to Load Weather'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Pune'), findsOneWidget);
    expect(find.text('27.4°C'), findsOneWidget);
  });

  testWidgets('displays cached weather with offline indicator when offline', (
    tester,
  ) async {
    var isOffline = false;
    final client = MockClient((_) async {
      if (isOffline) {
        throw const SocketException('Offline');
      }
      return http.Response(sampleForecast, 200);
    });
    final repo = await createRepo(client: client);

    // First fetch succeeds and populates SharedPreferences cache.
    await repo.getWeatherForCity(WeatherRepository.defaultCity);

    // Now simulate app launch while offline.
    isOffline = true;
    await tester.pumpWidget(WeatherApp(repository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Pune'), findsOneWidget);
    expect(find.text('27.4°C'), findsOneWidget);
    expect(find.text('Offline'), findsOneWidget);
  });

  testWidgets('handles denied location permission politely without crashing', (
    tester,
  ) async {
    final client = MockClient((_) async => http.Response(sampleForecast, 200));
    final repo = await createRepo(
      client: client,
      locationAdapter: FakeLocationAdapter(
        initialPermission: LocationPermission.denied,
        requestedPermission: LocationPermission.denied,
      ),
    );

    await tester.pumpWidget(WeatherApp(repository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Use current location'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Location permission was denied'),
      findsOneWidget,
    );
  });
}
