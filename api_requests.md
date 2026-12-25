# Open-Meteo requests (no API key)

1. Geocoding (city name -> coordinates)
   https://geocoding-api.open-meteo.com/v1/search?name=Pune&count=5&language=en&format=json
   - Found: `results` is a list; show the user `name`, `admin1` (state) and `country` to choose the right one.
   - Not found: there is NO `results` key. Check for it before reading it.

2. Forecast (coordinates -> weather)
   https://api.open-meteo.com/v1/forecast?latitude=18.52&longitude=73.86&current=temperature_2m,weather_code,wind_speed_10m&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=5
   - `current` holds the values now; `daily` holds lists (one value per day, same order as `daily.time`).
   - Units are in `current_units` and `daily_units`: show them (C, km/h).

Errors to handle
- No internet / timeout: show an error screen with Retry, and the last saved result if you have one.
- City not found: friendly message, keep the search box.
- HTTP error (status not 200): show a short message; do not crash on an unexpected body.
- Empty search: do not call the API.
