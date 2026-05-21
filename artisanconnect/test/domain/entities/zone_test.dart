import 'package:flutter_test/flutter_test.dart';
import 'package:artisanconnect/domain/entities/zone.dart';

void main() {
  group('Zone', () {
    test('creates with all required fields', () {
      const zone = Zone(
        id: 'uuid-1',
        name: 'Plateau',
        type: 'commune',
        latitude: 14.6928,
        longitude: -17.4441,
        isActive: true,
      );

      expect(zone.id, 'uuid-1');
      expect(zone.name, 'Plateau');
      expect(zone.type, 'commune');
      expect(zone.latitude, 14.6928);
      expect(zone.longitude, -17.4441);
      expect(zone.isActive, isTrue);
    });

    test('defaults isActive to true', () {
      const zone = Zone(
        id: 'uuid-2',
        name: 'Médina',
        type: 'commune',
      );

      expect(zone.isActive, isTrue);
      expect(zone.latitude, isNull);
      expect(zone.longitude, isNull);
    });

    test('supports copyWith', () {
      const zone = Zone(
        id: 'uuid-1',
        name: 'Plateau',
        type: 'commune',
        latitude: 14.6928,
        longitude: -17.4441,
        isActive: true,
      );

      final updated = zone.copyWith(name: 'Médina', latitude: 14.6810);
      expect(updated.id, 'uuid-1');
      expect(updated.name, 'Médina');
      expect(updated.latitude, 14.6810);
      expect(updated.longitude, -17.4441);
    });
  });
}
