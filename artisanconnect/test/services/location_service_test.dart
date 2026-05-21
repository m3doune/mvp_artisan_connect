import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:geolocator/geolocator.dart';
import 'package:artisanconnect/services/location_service.dart';

class MockGeolocator extends Mock implements GeolocatorPlatform {}

/// Helper to create Position with non-null timestamp.
Position _makePosition({
  double latitude = 0,
  double longitude = 0,
}) {
  return Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime(2026, 5, 21),
    accuracy: 0,
    altitude: 0,
    heading: 0,
    speed: 0,
    speedAccuracy: 0,
    altitudeAccuracy: 0,
    headingAccuracy: 0,
  );
}

void main() {
  late MockGeolocator mockGeolocator;

  setUp(() {
    mockGeolocator = MockGeolocator();
  });

  group('LocationService', () {
    test('checkPermission returns false when denied', () async {
      when(() => mockGeolocator.checkPermission())
          .thenAnswer((_) async => LocationPermission.denied);

      final service = LocationService(geolocator: mockGeolocator);
      final result = await service.checkPermission();

      expect(result, isFalse);
    });

    test('checkPermission returns true when granted', () async {
      when(() => mockGeolocator.checkPermission())
          .thenAnswer((_) async => LocationPermission.always);

      final service = LocationService(geolocator: mockGeolocator);
      final result = await service.checkPermission();

      expect(result, isTrue);
    });

    test('checkPermission returns true when whileInUse', () async {
      when(() => mockGeolocator.checkPermission())
          .thenAnswer((_) async => LocationPermission.whileInUse);

      final service = LocationService(geolocator: mockGeolocator);
      final result = await service.checkPermission();

      expect(result, isTrue);
    });

    test('requestPermission returns true when granted', () async {
      when(() => mockGeolocator.requestPermission())
          .thenAnswer((_) async => LocationPermission.always);

      final service = LocationService(geolocator: mockGeolocator);
      final result = await service.requestPermission();

      expect(result, isTrue);
    });

    test('requestPermission returns false when denied', () async {
      when(() => mockGeolocator.requestPermission())
          .thenAnswer((_) async => LocationPermission.denied);

      final service = LocationService(geolocator: mockGeolocator);
      final result = await service.requestPermission();

      expect(result, isFalse);
    });

    test('getCurrentPosition returns position', () async {
      when(() => mockGeolocator.getCurrentPosition(
            locationSettings: any(named: 'locationSettings'),
          )).thenAnswer((_) async => _makePosition(
            latitude: 14.6928,
            longitude: -17.4441,
          ));

      final service = LocationService(geolocator: mockGeolocator);
      final result = await service.getCurrentPosition();

      expect(result.latitude, 14.6928);
      expect(result.longitude, -17.4441);
    });

    test('getCurrentPosition throws when location disabled', () async {
      when(() => mockGeolocator.getCurrentPosition(
            locationSettings: any(named: 'locationSettings'),
          )).thenThrow(const LocationServiceDisabledException());

      final service = LocationService(geolocator: mockGeolocator);
      expect(
        () => service.getCurrentPosition(),
        throwsA(isA<LocationServiceDisabledException>()),
      );
    });
  });
}
