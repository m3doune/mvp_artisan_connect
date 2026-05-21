import 'dart:math';

import '../../domain/entities/zone.dart';

/// Utility for matching GPS coordinates to the nearest zone using
/// the Haversine formula for great-circle distance.
///
/// This is an approximate matching (T-03-03): uses commune center points,
/// not precise geofencing boundaries. A user near a commune border may
/// be matched to the wrong zone — acceptable for MVP.
class ZoneMatcher {
  ZoneMatcher._();

  /// Find the nearest zone to the given GPS coordinates.
  /// Returns null if the zones list is empty or all zones lack coordinates.
  static Zone? findNearestZone(
    double latitude,
    double longitude,
    List<Zone> zones,
  ) {
    if (zones.isEmpty) return null;

    Zone? nearest;
    double minDistance = double.infinity;

    for (final zone in zones) {
      if (zone.latitude == null || zone.longitude == null) continue;

      final distance = _haversineDistance(
        latitude,
        longitude,
        zone.latitude!,
        zone.longitude!,
      );

      if (distance < minDistance) {
        minDistance = distance;
        nearest = zone;
      }
    }

    return nearest;
  }

  /// Calculate the great-circle distance between two GPS coordinates
  /// using the Haversine formula.
  ///
  /// Returns distance in kilometers.
  static double _haversineDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371.0; // kilometers

    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  static double _toRadians(double degrees) {
    return degrees * pi / 180;
  }
}
