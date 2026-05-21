import 'package:geolocator/geolocator.dart';

/// Service for GPS-based location detection.
///
/// Handles permission checks, permission requests, and position acquisition.
/// GPS permission is requested lazily on first zone-dependent action (D-04),
/// NOT during onboarding. The last-selected zone is NOT persisted between
/// sessions (D-05).
class LocationService {
  final GeolocatorPlatform _geolocator;

  LocationService({GeolocatorPlatform? geolocator})
      : _geolocator = geolocator ?? GeolocatorPlatform.instance;

  /// Check if location permission has been granted.
  /// Returns true if permission is `always` or `whileInUse`.
  Future<bool> checkPermission() async {
    final status = await _geolocator.checkPermission();
    return status == LocationPermission.always ||
        status == LocationPermission.whileInUse;
  }

  /// Request location permission from the user.
  /// Returns true if permission was granted after the prompt.
  Future<bool> requestPermission() async {
    final status = await _geolocator.requestPermission();
    return status == LocationPermission.always ||
        status == LocationPermission.whileInUse;
  }

  /// Get the user's current GPS position.
  /// Throws LocationServiceDisabledException if location is disabled.
  /// Throws LocationPermissionDeniedException if permission denied.
  Future<Position> getCurrentPosition() async {
    return await _geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100, // Update only when moving 100m+
      ),
    );
  }

  /// Convenience: returns (latitude, longitude) tuple.
  Future<(double, double)> getCurrentLatLng() async {
    final pos = await getCurrentPosition();
    return (pos.latitude, pos.longitude);
  }
}
