/// Represents a single day's forecast parsed from Open-Meteo `daily` arrays.
class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemp,
    required this.minTemp,
    this.tempUnit = '°C',
  });

  final DateTime date;
  final int weatherCode;
  final double maxTemp;
  final double minTemp;
  final String tempUnit;

  /// Zips Open-Meteo `daily` parallel lists into typed [DailyForecast] models.
  static List<DailyForecast> fromOpenMeteoDaily(
    Map<String, dynamic> daily, {
    Map<String, dynamic>? units,
  }) {
    final times = daily['time'];
    final codes = daily['weather_code'];
    final maxTemps = daily['temperature_2m_max'];
    final minTemps = daily['temperature_2m_min'];

    if (times is! List ||
        codes is! List ||
        maxTemps is! List ||
        minTemps is! List) {
      throw const FormatException('Invalid daily forecast structure');
    }

    final unit = (units?['temperature_2m_max'] as String?) ?? '°C';
    final count = [
      times.length,
      codes.length,
      maxTemps.length,
      minTemps.length,
    ].reduce((a, b) => a < b ? a : b);

    final forecasts = <DailyForecast>[];
    for (var i = 0; i < count; i++) {
      final dateStr = times[i]?.toString();
      final parsedDate = dateStr != null ? DateTime.tryParse(dateStr) : null;
      final code = (codes[i] as num?)?.toInt();
      final maxT = (maxTemps[i] as num?)?.toDouble();
      final minT = (minTemps[i] as num?)?.toDouble();

      if (parsedDate != null && code != null && maxT != null && minT != null) {
        forecasts.add(
          DailyForecast(
            date: parsedDate,
            weatherCode: code,
            maxTemp: maxT,
            minTemp: minT,
            tempUnit: unit,
          ),
        );
      }
    }
    return forecasts;
  }

  /// Parses a cached [DailyForecast] JSON object.
  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    final dateStr = json['date'] as String?;
    final parsedDate = dateStr != null ? DateTime.tryParse(dateStr) : null;
    if (parsedDate == null) {
      throw const FormatException('Invalid cached daily forecast date');
    }
    return DailyForecast(
      date: parsedDate,
      weatherCode: (json['weather_code'] as num).toInt(),
      maxTemp: (json['max_temp'] as num).toDouble(),
      minTemp: (json['min_temp'] as num).toDouble(),
      tempUnit: (json['temp_unit'] as String?) ?? '°C',
    );
  }

  /// Serializes this [DailyForecast] for local caching.
  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'weather_code': weatherCode,
    'max_temp': maxTemp,
    'min_temp': minTemp,
    'temp_unit': tempUnit,
  };
}
