import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/daily_forecast.dart';
import '../utils/weather_code_helper.dart';

/// Displays a single day's forecast with weather icon, condition, and min/max temps.
class ForecastCard extends StatelessWidget {
  const ForecastCard({super.key, required this.forecast, this.isToday = false});

  final DailyForecast forecast;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final condition = WeatherCodeHelper.resolve(forecast.weatherCode);
    final dayTitle = isToday
        ? 'Today'
        : DateFormat('EEEE').format(forecast.date);
    final dateSubtitle = DateFormat('d MMM').format(forecast.date);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 96,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dayTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    dateSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(condition.icon, color: condition.color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                condition.description,
                style: theme.textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${forecast.maxTemp.toStringAsFixed(0)}${forecast.tempUnit}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${forecast.minTemp.toStringAsFixed(0)}${forecast.tempUnit}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
