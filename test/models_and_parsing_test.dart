import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/city.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/utils/weather_code_helper.dart';

void main() {
  group('Geocoding JSON parsing', () {
    test('parses sample_responses/geocoding_pune.json into City models', () {
      final raw = File('sample_responses/geocoding_pune.json')
          .readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;

      final cities = City.parseGeocodingResponse(decoded);

      expect(cities, hasLength(1));
      final pune = cities.first;
      expect(pune.id, 9000001);
      expect(pune.name, 'Pune');
      expect(pune.admin1, 'Maharashtra');
      expect(pune.country, 'India');
      expect(pune.latitude, closeTo(18.51957, 0.0001));
      expect(pune.longitude, closeTo(73.85535, 0.0001));
      expect(pune.subtitle, 'Maharashtra, India');
    });

    test(
      'handles sample_responses/geocoding_not_found.json without results key',
      () {
        final raw = File('sample_responses/geocoding_not_found.json')
            .readAsStringSync();
        final decoded = jsonDecode(raw) as Map<String, dynamic>;

        final cities = City.parseGeocodingResponse(decoded);

        expect(cities, isEmpty);
      },
    );
  });

  group('Forecast JSON parsing', () {
    test('parses sample_responses/forecast_pune.json into WeatherData', () {
      final raw = File('sample_responses/forecast_pune.json')
          .readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      const pune = City(
        id: 9000001,
        name: 'Pune',
        latitude: 18.51957,
        longitude: 73.85535,
        country: 'India',
        admin1: 'Maharashtra',
      );

      final weather = WeatherData.fromOpenMeteoJson(decoded, pune);

      expect(weather.city.name, 'Pune');
      expect(weather.temperature, 27.4);
      expect(weather.temperatureUnit, '°C');
      expect(weather.weatherCode, 2);
      expect(weather.windSpeed, 9.7);
      expect(weather.windSpeedUnit, 'km/h');
      expect(weather.dailyForecast, hasLength(5));
      expect(weather.dailyForecast.first.maxTemp, 30.1);
      expect(weather.dailyForecast.first.minTemp, 14.2);
      expect(weather.dailyForecast.last.weatherCode, 80);
    });
  });

  group('WMO weather code mapping', () {
    test('loads wmo_weather_codes.json and maps standard conditions', () {
      final raw = File('wmo_weather_codes.json').readAsStringSync();
      WeatherCodeHelper.loadFromJsonString(raw);

      expect(WeatherCodeHelper.resolve(0).description, 'Clear sky');
      expect(WeatherCodeHelper.resolve(0).icon, Icons.wb_sunny_rounded);

      expect(WeatherCodeHelper.resolve(3).description, 'Overcast');
      expect(WeatherCodeHelper.resolve(3).icon, Icons.cloud_rounded);

      expect(WeatherCodeHelper.resolve(45).description, 'Fog');
      expect(WeatherCodeHelper.resolve(45).icon, Icons.foggy);

      expect(WeatherCodeHelper.resolve(51).description, 'Light drizzle');
      expect(WeatherCodeHelper.resolve(51).icon, Icons.grain_rounded);

      expect(WeatherCodeHelper.resolve(61).description, 'Slight rain');
      expect(WeatherCodeHelper.resolve(61).icon, Icons.water_drop_rounded);

      expect(WeatherCodeHelper.resolve(71).description, 'Slight snowfall');
      expect(WeatherCodeHelper.resolve(71).icon, Icons.ac_unit_rounded);

      expect(WeatherCodeHelper.resolve(95).description, 'Thunderstorm');
      expect(WeatherCodeHelper.resolve(95).icon, Icons.thunderstorm_rounded);
    });

    test('handles unknown weather codes gracefully', () {
      final unknown = WeatherCodeHelper.resolve(999);
      expect(unknown.description, 'Unknown condition');
      expect(unknown.icon, Icons.help_outline_rounded);
    });
  });
}
