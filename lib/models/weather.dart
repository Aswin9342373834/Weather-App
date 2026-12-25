import 'city.dart';
import 'daily_forecast.dart';

/// Complete weather snapshot for a [City], including current conditions and
/// a five-day daily forecast.
class WeatherData {
  const WeatherData({
    required this.city,
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.observationTime,
    required this.fetchedAt,
    required this.dailyForecast,
    this.feelsLike,
    this.humidity,
    this.temperatureUnit = '°C',
    this.windSpeedUnit = 'km/h',
    this.timezone = 'auto',
    this.isFromCache = false,
  });

  final City city;
  final double temperature;
  final double? feelsLike;
  final int? humidity;
  final double windSpeed;
  final int weatherCode;
  final String temperatureUnit;
  final String windSpeedUnit;
  final String timezone;
  final DateTime observationTime;
  final DateTime fetchedAt;
  final List<DailyForecast> dailyForecast;
  final bool isFromCache;

  /// Returns a copy of this [WeatherData] with [isFromCache] updated.
  WeatherData copyWith({bool? isFromCache, DateTime? fetchedAt}) {
    return WeatherData(
      city: city,
      temperature: temperature,
      feelsLike: feelsLike,
      humidity: humidity,
      windSpeed: windSpeed,
      weatherCode: weatherCode,
      temperatureUnit: temperatureUnit,
      windSpeedUnit: windSpeedUnit,
      timezone: timezone,
      observationTime: observationTime,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      dailyForecast: dailyForecast,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  /// Parses an Open-Meteo `/v1/forecast` JSON response into [WeatherData].
  factory WeatherData.fromOpenMeteoJson(
    Map<String, dynamic> json,
    City city, {
    DateTime? fetchedAt,
  }) {
    final current = json['current'];
    final daily = json['daily'];
    if (current is! Map<String, dynamic> || daily is! Map<String, dynamic>) {
      throw const FormatException(
        'Forecast JSON missing current or daily data',
      );
    }

    final currentUnits = json['current_units'] as Map<String, dynamic>?;
    final dailyUnits = json['daily_units'] as Map<String, dynamic>?;

    final temp = (current['temperature_2m'] as num?)?.toDouble();
    final wind = (current['wind_speed_10m'] as num?)?.toDouble();
    final code = (current['weather_code'] as num?)?.toInt();
    final timeStr = current['time'] as String?;
    final parsedTime = timeStr != null ? DateTime.tryParse(timeStr) : null;

    if (temp == null || wind == null || code == null || parsedTime == null) {
      throw const FormatException(
        'Forecast current object missing required fields',
      );
    }

    final feelsLike = (current['apparent_temperature'] as num?)?.toDouble();
    final humidity = (current['relative_humidity_2m'] as num?)?.toInt();

    return WeatherData(
      city: city,
      temperature: temp,
      feelsLike: feelsLike,
      humidity: humidity,
      windSpeed: wind,
      weatherCode: code,
      temperatureUnit: (currentUnits?['temperature_2m'] as String?) ?? '°C',
      windSpeedUnit: (currentUnits?['wind_speed_10m'] as String?) ?? 'km/h',
      timezone: (json['timezone'] as String?) ?? city.timezone ?? 'auto',
      observationTime: parsedTime,
      fetchedAt: fetchedAt ?? DateTime.now(),
      dailyForecast: DailyForecast.fromOpenMeteoDaily(daily, units: dailyUnits),
    );
  }

  /// Parses a cached [WeatherData] JSON object from SharedPreferences.
  factory WeatherData.fromCacheJson(Map<String, dynamic> json) {
    final cityJson = json['city'];
    final dailyList = json['daily_forecast'];
    if (cityJson is! Map<String, dynamic> || dailyList is! List) {
      throw const FormatException('Invalid cached weather payload');
    }

    return WeatherData(
      city: City.fromJson(cityJson),
      temperature: (json['temperature'] as num).toDouble(),
      feelsLike: (json['feels_like'] as num?)?.toDouble(),
      humidity: (json['humidity'] as num?)?.toInt(),
      windSpeed: (json['wind_speed'] as num).toDouble(),
      weatherCode: (json['weather_code'] as num).toInt(),
      temperatureUnit: (json['temperature_unit'] as String?) ?? '°C',
      windSpeedUnit: (json['wind_speed_unit'] as String?) ?? 'km/h',
      timezone: (json['timezone'] as String?) ?? 'auto',
      observationTime: DateTime.parse(json['observation_time'] as String),
      fetchedAt: DateTime.parse(json['fetched_at'] as String),
      dailyForecast: dailyList
          .whereType<Map<String, dynamic>>()
          .map(DailyForecast.fromJson)
          .toList(growable: false),
      isFromCache: true,
    );
  }

  /// Serializes this [WeatherData] for SharedPreferences storage.
  Map<String, dynamic> toCacheJson() => {
    'city': city.toJson(),
    'temperature': temperature,
    if (feelsLike != null) 'feels_like': feelsLike,
    if (humidity != null) 'humidity': humidity,
    'wind_speed': windSpeed,
    'weather_code': weatherCode,
    'temperature_unit': temperatureUnit,
    'wind_speed_unit': windSpeedUnit,
    'timezone': timezone,
    'observation_time': observationTime.toIso8601String(),
    'fetched_at': fetchedAt.toIso8601String(),
    'daily_forecast': dailyForecast.map((d) => d.toJson()).toList(),
  };
}
