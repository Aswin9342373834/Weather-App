import 'package:flutter/material.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../repositories/weather_repository.dart';
import '../services/location_service.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/forecast_card.dart';
import '../widgets/weather_details.dart';
import '../widgets/weather_error.dart';
import '../widgets/weather_loading.dart';
import 'city_search_screen.dart';
import 'forecast_screen.dart';

/// Main weather dashboard showing current conditions, metrics, and 5-day forecast.
class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({
    super.key,
    required this.repository,
    this.initialCity,
  });

  final WeatherRepository repository;
  final City? initialCity;

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen> {
  WeatherData? _weather;
  City? _activeCity;
  String? _errorMessage;
  bool _isLoading = true;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _initializeWeather();
  }

  Future<void> _initializeWeather() async {
    final cachedWeather = widget.repository.loadCachedWeather();
    final savedCity = widget.repository.loadLastSelectedCity();
    final targetCity =
        widget.initialCity ?? savedCity ?? WeatherRepository.defaultCity;

    _activeCity = targetCity;

    if (cachedWeather != null) {
      setState(() {
        _weather = cachedWeather;
        _isLoading = false;
      });
    }

    await _loadWeatherForCity(targetCity, showLoading: cachedWeather == null);
  }

  Future<void> _loadWeatherForCity(City city, {bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    _activeCity = city;
    final result = await widget.repository.getWeatherForCity(city);
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.weather != null) {
        _weather = result.weather;
        _errorMessage = result.error?.message;
      } else {
        _weather = null;
        _errorMessage = result.error?.message ?? 'Unable to load weather data.';
      }
    });
  }

  Future<void> _openCitySearch() async {
    final selectedCity = await Navigator.of(context).push<City>(
      MaterialPageRoute(
        builder: (_) => CitySearchScreen(repository: widget.repository),
      ),
    );
    if (selectedCity != null && mounted) {
      await _loadWeatherForCity(selectedCity);
    }
  }

  Future<void> _useDeviceLocation() async {
    if (_isLocating) return;
    setState(() => _isLocating = true);

    final locationResult = await widget.repository.getCurrentLocation();
    if (!mounted) return;

    setState(() => _isLocating = false);

    if (locationResult.isSuccess) {
      final localCity = City(
        id: 0,
        name: 'Current Location',
        latitude: locationResult.latitude!,
        longitude: locationResult.longitude!,
        country: '',
      );
      await _loadWeatherForCity(localCity);
    } else {
      final message =
          locationResult.message ??
          'Location unavailable. Please search for a city manually.';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            behavior: SnackBarBehavior.floating,
            action:
                locationResult.status == LocationStatus.denied ||
                    locationResult.status == LocationStatus.deniedForever
                ? SnackBarAction(label: 'Search', onPressed: _openCitySearch)
                : null,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
        actions: [
          IconButton(
            tooltip: 'Use current location',
            onPressed: _isLocating ? null : _useDeviceLocation,
            icon: _isLocating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location_rounded),
          ),
          IconButton(
            tooltip: 'Search city',
            onPressed: _openCitySearch,
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading
                ? null
                : () {
                    final city = _activeCity ?? WeatherRepository.defaultCity;
                    _loadWeatherForCity(city);
                  },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _buildBody(theme, colorScheme),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (_isLoading && _weather == null) {
      return const SingleChildScrollView(child: WeatherLoading());
    }

    if (_weather == null && _errorMessage != null) {
      return WeatherError(
        message: _errorMessage!,
        onRetry: () {
          final city = _activeCity ?? WeatherRepository.defaultCity;
          _loadWeatherForCity(city);
        },
        onSearchCity: _openCitySearch,
      );
    }

    final weather = _weather!;
    final forecastItems = weather.dailyForecast.take(5).toList(growable: false);

    return RefreshIndicator(
      onRefresh: () async {
        final city = _activeCity ?? weather.city;
        await _loadWeatherForCity(city, showLoading: false);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (weather.isFromCache) ...[
            Card(
              color: colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 18,
                      color: colorScheme.onTertiaryContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage ??
                            'Offline mode: showing last saved weather.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onTertiaryContainer,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        final city = _activeCity ?? weather.city;
                        _loadWeatherForCity(city);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          CurrentWeatherCard(weather: weather),
          const SizedBox(height: 16),
          WeatherDetails(weather: weather),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '5-Day Forecast',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ForecastScreen(weather: weather),
                    ),
                  );
                },
                icon: const Icon(Icons.calendar_today_rounded, size: 16),
                label: const Text('Details'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(forecastItems.length, (index) {
            return ForecastCard(
              forecast: forecastItems[index],
              isToday: index == 0,
            );
          }),
        ],
      ),
    );
  }
}
