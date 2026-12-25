import 'package:geolocator/geolocator.dart';

/// Outcome of requesting the device's current GPS coordinates.
enum LocationStatus { success, serviceDisabled, denied, deniedForever, error }

/// Structured result returned by [LocationService].
class LocationResult {
  const LocationResult({
    required this.status,
    this.latitude,
    this.longitude,
    this.message,
  });

  final LocationStatus status;
  final double? latitude;
  final double? longitude;
  final String? message;

  bool get isSuccess =>
      status == LocationStatus.success && latitude != null && longitude != null;
}

/// Abstraction over [Geolocator] for testability.
abstract class LocationPlatformAdapter {
  Future<bool> isLocationServiceEnabled();
  Future<LocationPermission> checkPermission();
  Future<LocationPermission> requestPermission();
  Future<Position> getCurrentPosition();
}

class GeolocatorPlatformAdapter implements LocationPlatformAdapter {
  const GeolocatorPlatformAdapter();

  @override
  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationPermission> checkPermission() => Geolocator.checkPermission();

  @override
  Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();

  @override
  Future<Position> getCurrentPosition() => Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.low,
      timeLimit: Duration(seconds: 10),
    ),
  );
}

/// Handles optional device location permission checks and coordinate lookup.
class LocationService {
  LocationService({LocationPlatformAdapter? adapter})
    : _adapter = adapter ?? const GeolocatorPlatformAdapter();

  final LocationPlatformAdapter _adapter;

  /// Requests permission if needed and returns the current coordinates.
  ///
  /// Does not repeatedly prompt if permission is permanently denied.
  Future<LocationResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await _adapter.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          status: LocationStatus.serviceDisabled,
          message: 'Location services are disabled. You can still search for any city manually.',
        );
      }

      var permission = await _adapter.checkPermission();
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          status: LocationStatus.deniedForever,
          message: 'Location permission is permanently denied. Enable it in Settings or search for a city manually.',
        );
      }

      if (permission == LocationPermission.denied) {
        permission = await _adapter.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResult(
            status: LocationStatus.denied,
            message: 'Location permission was denied. You can search for any city manually.',
          );
        }
        if (permission == LocationPermission.deniedForever) {
          return const LocationResult(
            status: LocationStatus.deniedForever,
            message: 'Location permission is permanently denied. Enable it in Settings or search for a city manually.',
          );
        }
      }

      final position = await _adapter.getCurrentPosition();
      return LocationResult(
        status: LocationStatus.success,
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      return const LocationResult(
        status: LocationStatus.error,
        message: 'Could not determine your current location. Please search for a city manually.',
      );
    }
  }
}
