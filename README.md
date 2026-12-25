# Flutter Weather App (Open-Meteo Live API)

A production-quality Material 3 Flutter weather application powered by the free **Open-Meteo Geocoding & Forecast APIs** (no API key required). Built with a clean layered architecture, typed JSON models, offline caching via `SharedPreferences`, optional device GPS location support, and comprehensive unit & widget tests.

---

## Features

- **Live Current Weather Dashboard**: Displays city name, region/country, current temperature (`°C`), feels-like temperature (`°C`), humidity (`%`), wind speed (`km/h`), today's date, last updated timestamp, and WMO weather condition with icons.
- **City Search**: Search any city worldwide via Open-Meteo Geocoding API with validation for empty queries, friendly "City not found" handling (when `results` is absent), and API error recovery.
- **5-Day Daily Forecast**: Dedicated forecast view and dashboard preview showing daily condition, weather icon, minimum temperature, and maximum temperature.
- **WMO Weather Code Mapping**: Loads `assets/data/wmo_weather_codes.json` to map WMO codes across clear, cloudy, fog, drizzle, rain, showers, snow, and thunderstorm conditions, with graceful fallback for unknown codes.
- **Loading & Error Handling**: Material 3 loading skeleton, 10-second request timeouts, network/offline detection, safe JSON parsing, and a one-tap **Retry** action.
- **Offline Caching**: Persists the last selected city, last successful weather payload, and update timestamp in `SharedPreferences` to display cached weather with an **Offline** badge when disconnected.
- **Optional Device Location**: Requests location permission politely using `geolocator`, never repeatedly prompts when permanently denied, and keeps manual city search accessible at all times.

---

## Technology Stack

- **Framework**: Flutter 3.47.8 & Dart 3.13.7 (Material 3)
- **Networking**: `http` (`^1.2.2`)
- **Location**: `geolocator` (`^13.0.2`)
- **Local Storage**: `shared_preferences` (`^2.3.3`)
- **Formatting**: `intl` (`^0.20.2`)

---

## Open-Meteo API Details

No API key is required.

1. **Geocoding API**
   ```
   https://geocoding-api.open-meteo.com/v1/search?name={query}&count=5&language=en&format=json
   ```
   - Parses `results` (`name`, `admin1`, `country`, `latitude`, `longitude`, `timezone`).
   - Handles responses without a `results` key as an empty result set ("City not found").

2. **Forecast API**
   ```
   https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lon}&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=5
   ```
   - Parses `current`, `current_units`, `daily`, and `daily_units` into typed Dart models.

---

## Application Architecture

```text
lib/
  main.dart
  models/
    city.dart
    daily_forecast.dart
    weather.dart
  repositories/
    weather_repository.dart
  screens/
    weather_home_screen.dart
    city_search_screen.dart
    forecast_screen.dart
  services/
    geocoding_service.dart
    location_service.dart
    weather_service.dart
  theme/
    app_theme.dart
  utils/
    weather_code_helper.dart
  widgets/
    current_weather_card.dart
    forecast_card.dart
    weather_details.dart
    weather_error.dart
    weather_loading.dart
assets/
  data/
    wmo_weather_codes.json
```

---

## JSON Parsing, Error Handling & Offline Caching

- **Typed Models**: `City`, `WeatherData`, and `DailyForecast` validate required fields and throw `FormatException` on malformed payloads, which `WeatherService` and `GeocodingService` convert into typed `WeatherApiException` errors (`network`, `timeout`, `server`, `parsing`).
- **Offline Fallback**: `WeatherRepository.getWeatherForCity` caches every successful response (`cached_city_v1`, `cached_weather_v1`, `cached_timestamp_v1`). When offline or timed out, it returns the cached `WeatherData` with `isFromCache = true` alongside the error so the UI displays a clear offline banner and badge.

---

## Installation & Running

```bash
flutter pub get
flutter run
```

---

## Testing Results

- `dart format lib test`: 21 files formatted with 0 changes needed.
- `flutter analyze`: **No issues found!**
- `flutter test`: **17/17 tests passed**, covering:
  - Geocoding JSON parsing (`sample_responses/geocoding_pune.json`)
  - Missing `results` key handling (`sample_responses/geocoding_not_found.json`)
  - Forecast JSON parsing (`sample_responses/forecast_pune.json`)
  - WMO weather code mapping & unknown code fallback (`wmo_weather_codes.json`)
  - Empty city search (skips API call)
  - API timeout (`TimeoutException`) and network failure (`SocketException`)
  - Loading indicator, error screen + Retry recovery, offline cached weather display, Celsius/`km/h` units, and denied location permission handling

---

## Emulator Screenshots

| Weather Dashboard | City Search | 5-Day Forecast |
| :---: | :---: | :---: |
| ![Weather Dashboard](screenshots/01_weather_dashboard.png) | ![City Search](screenshots/02_city_search.png) | ![5-Day Forecast](screenshots/03_five_day_forecast.png) |

| Loading State | Error State | Offline Cached Weather |
| :---: | :---: | :---: |
| ![Loading State](screenshots/04_loading_state.png) | ![Error State](screenshots/05_error_state.png) | ![Offline Cached Weather](screenshots/06_offline_cached_weather.png) |

---

## APK Build Instructions

```bash
# Build Debug APK
flutter build apk --debug

# Build Release APK
flutter build apk --release
```

Output locations:
- Debug APK: `build/app/outputs/flutter-apk/app-debug.apk`
- Release APK: `build/app/outputs/flutter-apk/app-release.apk`
