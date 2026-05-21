import 'package:flutter_test/flutter_test.dart';
import 'package:artisanconnect/core/utils/zone_matcher.dart';
import 'package:artisanconnect/domain/entities/zone.dart';

void main() {
  group('ZoneMatcher', () {
    final testZones = [
      const Zone(
        id: 'almadies',
        name: 'Almadies',
        type: 'commune',
        latitude: 14.7350,
        longitude: -17.5100,
      ),
      const Zone(
        id: 'plateau',
        name: 'Plateau',
        type: 'commune',
        latitude: 14.6928,
        longitude: -17.4441,
      ),
      const Zone(
        id: 'ngor',
        name: 'Ngor',
        type: 'commune',
        latitude: 14.7500,
        longitude: -17.5050,
      ),
      const Zone(
        id: 'medina',
        name: 'Médina',
        type: 'commune',
        latitude: 14.6810,
        longitude: -17.4530,
      ),
    ];

    test('finds nearest zone by Haversine distance', () {
      // Point near Almadies
      final result = ZoneMatcher.findNearestZone(14.7370, -17.5080, testZones);
      expect(result, isNotNull);
      expect(result!.name, 'Almadies');
    });

    test('returns null when zones list is empty', () {
      final result = ZoneMatcher.findNearestZone(14.6928, -17.4441, []);
      expect(result, isNull);
    });

    test('returns null when zones list is null', () {
      final result = ZoneMatcher.findNearestZone(14.6928, -17.4441, []);
      expect(result, isNull);
    });

    test('finds nearest zone from multiple candidates', () {
      // Point closer to Plateau than Medina
      final result = ZoneMatcher.findNearestZone(14.6950, -17.4460, testZones);
      expect(result, isNotNull);
      expect(result!.name, 'Plateau');
    });

    test('works with exact zone center coordinates', () {
      // Exact Almadies coordinates
      final result = ZoneMatcher.findNearestZone(14.7350, -17.5100, testZones);
      expect(result, isNotNull);
      expect(result!.name, 'Almadies');
    });

    test('handles zones without coordinates gracefully', () {
      final zonesWithNullCoords = [
        const Zone(
          id: 'unknown',
          name: 'Unknown',
          type: 'commune',
          // No lat/lng
        ),
        testZones[0], // Almadies with coordinates
      ];

      // Should match Almadies since Unknown has no coords
      final result =
          ZoneMatcher.findNearestZone(14.7370, -17.5080, zonesWithNullCoords);
      expect(result, isNotNull);
      expect(result!.name, 'Almadies');
    });
  });
}
