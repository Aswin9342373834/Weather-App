import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../widgets/forecast_card.dart';

/// Dedicated screen displaying the full 5-day forecast for a city.
class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key, required this.weather});

  final WeatherData weather;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('${weather.city.name} • 5-Day Forecast')),
      body: weather.dailyForecast.isEmpty
          ? Center(
              child: Text(
                'No forecast data available.',
                style: theme.textTheme.bodyLarge,
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (weather.city.subtitle.isNotEmpty) ...[
                  Text(
                    weather.city.subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                ...List.generate(weather.dailyForecast.length, (index) {
                  return ForecastCard(
                    forecast: weather.dailyForecast[index],
                    isToday: index == 0,
                  );
                }),
              ],
            ),
    );
  }
}
