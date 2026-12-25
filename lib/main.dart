import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'repositories/weather_repository.dart';
import 'screens/weather_home_screen.dart';
import 'services/geocoding_service.dart';
import 'services/location_service.dart';
import 'services/weather_service.dart';
import 'theme/app_theme.dart';
import 'utils/weather_code_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WeatherCodeHelper.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  final repository = WeatherRepository(
    weatherService: WeatherService(),
    geocodingService: GeocodingService(),
    locationService: LocationService(),
    preferences: preferences,
  );

  runApp(WeatherApp(repository: repository));
}

/// Root widget of the Open-Meteo Weather App.
class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key, required this.repository});

  final WeatherRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system,
      home: WeatherHomeScreen(repository: repository),
    );
  }
}
