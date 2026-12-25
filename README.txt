VirtualWorks App Development internship
Task 4: Weather App with a Live API
============================================================

Sample API responses for offline development, the weather-code table and the request URLs.

WHAT IS INSIDE
--------------
- api_requests.md
    The exact geocoding and forecast URLs, which fields to request, and the error cases to
    handle.
- sample_responses/forecast_pune.json
    Example forecast answer (current + 5 days) in the shape of the real API, for offline
    development and tests.
- sample_responses/geocoding_not_found.json
    Example answer for a city that does not exist: note there is NO "results" key at all.
- sample_responses/geocoding_pune.json
    Example geocoding answer for "Pune" (shape of the real API; values for practice).
- wmo_weather_codes.json
    Open-Meteo weather_code values (WMO codes) with a plain description and a suggested icon
    name.

USEFUL LINKS
------------
- Open-Meteo forecast API docs: https://open-meteo.com/en/docs
- Open-Meteo geocoding API docs: https://open-meteo.com/en/docs/geocoding-api

HOW TO USE THESE FILES
----------------------
1. Read api_requests.md for the two URLs and the parameters to use.
2. Build your model classes against sample_responses/, so you can test parsing without
   internet.
3. Handle the not-found case: the geocoding answer then has no "results" key (see
   geocoding_not_found.json).
4. Map weather_code to text and icons with wmo_weather_codes.json, and test airplane mode
   for the error screen.

GOOD TO KNOW
------------
- The sample values are made up; the live API returns current data.

These files were made by VirtualWorks for internship practice. You may use them in this
task and show your finished work in your portfolio.
