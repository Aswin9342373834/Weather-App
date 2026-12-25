import 'package:flutter/material.dart';

import '../models/weather.dart';

/// Displays secondary current weather metrics: wind speed, humidity, and feels-like.
class WeatherDetails extends StatelessWidget {
  const WeatherDetails({super.key, required this.weather});

  final WeatherData weather;

  @override
  Widget build(BuildContext context) {
    final feelsLikeValue = weather.feelsLike != null
        ? '${weather.feelsLike!.toStringAsFixed(1)}${weather.temperatureUnit}'
        : '--';
    final humidityValue = weather.humidity != null
        ? '${weather.humidity}%'
        : '--';
    final windValue =
        '${weather.windSpeed.toStringAsFixed(1)} ${weather.windSpeedUnit}';

    return Row(
      children: [
        Expanded(
          child: _MetricTile(
            icon: Icons.air_rounded,
            label: 'Wind',
            value: windValue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MetricTile(
            icon: Icons.water_drop_outlined,
            label: 'Humidity',
            value: humidityValue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MetricTile(
            icon: Icons.thermostat_rounded,
            label: 'Feels Like',
            value: feelsLikeValue,
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: colorScheme.primary, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
