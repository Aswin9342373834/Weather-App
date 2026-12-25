import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Metadata for a WMO weather code, including description and UI icon.
class WeatherCodeInfo {
  const WeatherCodeInfo({
    required this.code,
    required this.description,
    required this.iconName,
    required this.icon,
    required this.color,
  });

  final int code;
  final String description;
  final String iconName;
  final IconData icon;
  final Color color;
}

/// Maps Open-Meteo WMO weather codes to human-readable descriptions and icons.
class WeatherCodeHelper {
  WeatherCodeHelper._();

  static final Map<int, WeatherCodeInfo> _codes =
      Map<int, WeatherCodeInfo>.from(_defaultCodes);

  static bool _loadedFromAsset = false;

  /// Loads WMO weather code definitions from the bundled JSON asset.
  ///
  /// Falls back gracefully to the built-in table if loading fails.
  static Future<void> ensureInitialized({AssetBundle? bundle}) async {
    if (_loadedFromAsset) return;
    try {
      final source = await (bundle ?? rootBundle).loadString(
        'assets/data/wmo_weather_codes.json',
      );
      loadFromJsonString(source);
      _loadedFromAsset = true;
    } catch (_) {
      // Built-in defaults already cover all standard WMO codes.
    }
  }

  /// Parses a JSON array matching `wmo_weather_codes.json` into the lookup map.
  static void loadFromJsonString(String jsonString) {
    final decoded = jsonDecode(jsonString);
    if (decoded is! List) return;

    for (final entry in decoded) {
      if (entry is Map<String, dynamic>) {
        final code = entry['code'];
        final description = entry['description'];
        final iconName = entry['icon'];
        if (code is int && description is String && iconName is String) {
          _codes[code] = WeatherCodeInfo(
            code: code,
            description: description,
            iconName: iconName,
            icon: _iconForName(iconName),
            color: _colorForName(iconName),
          );
        }
      }
    }
  }

  /// Returns the [WeatherCodeInfo] for [code], or a safe fallback if unknown.
  static WeatherCodeInfo resolve(int? code) {
    if (code != null && _codes.containsKey(code)) {
      return _codes[code]!;
    }
    return WeatherCodeInfo(
      code: code ?? -1,
      description: 'Unknown condition',
      iconName: 'unknown',
      icon: Icons.help_outline_rounded,
      color: const Color(0xFF78909C),
    );
  }

  static IconData _iconForName(String iconName) {
    switch (iconName) {
      case 'sun':
        return Icons.wb_sunny_rounded;
      case 'sun-cloud':
        return Icons.wb_cloudy_rounded;
      case 'cloud':
        return Icons.cloud_rounded;
      case 'fog':
        return Icons.foggy;
      case 'drizzle':
        return Icons.grain_rounded;
      case 'rain':
        return Icons.water_drop_rounded;
      case 'showers':
        return Icons.umbrella_rounded;
      case 'snow':
        return Icons.ac_unit_rounded;
      case 'storm':
        return Icons.thunderstorm_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  static Color _colorForName(String iconName) {
    switch (iconName) {
      case 'sun':
        return const Color(0xFFF59E0B);
      case 'sun-cloud':
        return const Color(0xFF60A5FA);
      case 'cloud':
        return const Color(0xFF64748B);
      case 'fog':
        return const Color(0xFF94A3B8);
      case 'drizzle':
        return const Color(0xFF38BDF8);
      case 'rain':
        return const Color(0xFF2563EB);
      case 'showers':
        return const Color(0xFF1D4ED8);
      case 'snow':
        return const Color(0xFF0EA5E9);
      case 'storm':
        return const Color(0xFF7C3AED);
      default:
        return const Color(0xFF78909C);
    }
  }

  static final Map<int, WeatherCodeInfo> _defaultCodes = {
    0: const WeatherCodeInfo(
      code: 0,
      description: 'Clear sky',
      iconName: 'sun',
      icon: Icons.wb_sunny_rounded,
      color: Color(0xFFF59E0B),
    ),
    1: const WeatherCodeInfo(
      code: 1,
      description: 'Mainly clear',
      iconName: 'sun-cloud',
      icon: Icons.wb_cloudy_rounded,
      color: Color(0xFF60A5FA),
    ),
    2: const WeatherCodeInfo(
      code: 2,
      description: 'Partly cloudy',
      iconName: 'sun-cloud',
      icon: Icons.wb_cloudy_rounded,
      color: Color(0xFF60A5FA),
    ),
    3: const WeatherCodeInfo(
      code: 3,
      description: 'Overcast',
      iconName: 'cloud',
      icon: Icons.cloud_rounded,
      color: Color(0xFF64748B),
    ),
    45: const WeatherCodeInfo(
      code: 45,
      description: 'Fog',
      iconName: 'fog',
      icon: Icons.foggy,
      color: Color(0xFF94A3B8),
    ),
    48: const WeatherCodeInfo(
      code: 48,
      description: 'Depositing rime fog',
      iconName: 'fog',
      icon: Icons.foggy,
      color: Color(0xFF94A3B8),
    ),
    51: const WeatherCodeInfo(
      code: 51,
      description: 'Light drizzle',
      iconName: 'drizzle',
      icon: Icons.grain_rounded,
      color: Color(0xFF38BDF8),
    ),
    53: const WeatherCodeInfo(
      code: 53,
      description: 'Moderate drizzle',
      iconName: 'drizzle',
      icon: Icons.grain_rounded,
      color: Color(0xFF38BDF8),
    ),
    55: const WeatherCodeInfo(
      code: 55,
      description: 'Dense drizzle',
      iconName: 'drizzle',
      icon: Icons.grain_rounded,
      color: Color(0xFF38BDF8),
    ),
    56: const WeatherCodeInfo(
      code: 56,
      description: 'Light freezing drizzle',
      iconName: 'drizzle',
      icon: Icons.grain_rounded,
      color: Color(0xFF38BDF8),
    ),
    57: const WeatherCodeInfo(
      code: 57,
      description: 'Dense freezing drizzle',
      iconName: 'drizzle',
      icon: Icons.grain_rounded,
      color: Color(0xFF38BDF8),
    ),
    61: const WeatherCodeInfo(
      code: 61,
      description: 'Slight rain',
      iconName: 'rain',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF2563EB),
    ),
    63: const WeatherCodeInfo(
      code: 63,
      description: 'Moderate rain',
      iconName: 'rain',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF2563EB),
    ),
    65: const WeatherCodeInfo(
      code: 65,
      description: 'Heavy rain',
      iconName: 'rain',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF2563EB),
    ),
    66: const WeatherCodeInfo(
      code: 66,
      description: 'Light freezing rain',
      iconName: 'rain',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF2563EB),
    ),
    67: const WeatherCodeInfo(
      code: 67,
      description: 'Heavy freezing rain',
      iconName: 'rain',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF2563EB),
    ),
    71: const WeatherCodeInfo(
      code: 71,
      description: 'Slight snowfall',
      iconName: 'snow',
      icon: Icons.ac_unit_rounded,
      color: Color(0xFF0EA5E9),
    ),
    73: const WeatherCodeInfo(
      code: 73,
      description: 'Moderate snowfall',
      iconName: 'snow',
      icon: Icons.ac_unit_rounded,
      color: Color(0xFF0EA5E9),
    ),
    75: const WeatherCodeInfo(
      code: 75,
      description: 'Heavy snowfall',
      iconName: 'snow',
      icon: Icons.ac_unit_rounded,
      color: Color(0xFF0EA5E9),
    ),
    77: const WeatherCodeInfo(
      code: 77,
      description: 'Snow grains',
      iconName: 'snow',
      icon: Icons.ac_unit_rounded,
      color: Color(0xFF0EA5E9),
    ),
    80: const WeatherCodeInfo(
      code: 80,
      description: 'Slight rain showers',
      iconName: 'showers',
      icon: Icons.umbrella_rounded,
      color: Color(0xFF1D4ED8),
    ),
    81: const WeatherCodeInfo(
      code: 81,
      description: 'Moderate rain showers',
      iconName: 'showers',
      icon: Icons.umbrella_rounded,
      color: Color(0xFF1D4ED8),
    ),
    82: const WeatherCodeInfo(
      code: 82,
      description: 'Violent rain showers',
      iconName: 'showers',
      icon: Icons.umbrella_rounded,
      color: Color(0xFF1D4ED8),
    ),
    85: const WeatherCodeInfo(
      code: 85,
      description: 'Slight snow showers',
      iconName: 'snow',
      icon: Icons.ac_unit_rounded,
      color: Color(0xFF0EA5E9),
    ),
    86: const WeatherCodeInfo(
      code: 86,
      description: 'Heavy snow showers',
      iconName: 'snow',
      icon: Icons.ac_unit_rounded,
      color: Color(0xFF0EA5E9),
    ),
    95: const WeatherCodeInfo(
      code: 95,
      description: 'Thunderstorm',
      iconName: 'storm',
      icon: Icons.thunderstorm_rounded,
      color: Color(0xFF7C3AED),
    ),
    96: const WeatherCodeInfo(
      code: 96,
      description: 'Thunderstorm with slight hail',
      iconName: 'storm',
      icon: Icons.thunderstorm_rounded,
      color: Color(0xFF7C3AED),
    ),
    99: const WeatherCodeInfo(
      code: 99,
      description: 'Thunderstorm with heavy hail',
      iconName: 'storm',
      icon: Icons.thunderstorm_rounded,
      color: Color(0xFF7C3AED),
    ),
  };
}
