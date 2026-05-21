import 'package:flutter_test/flutter_test.dart';
import 'package:artisanconnect/core/constants/seed_data.dart';

void main() {
  group('SeedData', () {
    group('categories', () {
      test('has exactly 13 categories', () {
        expect(SeedData.categories.length, 13);
      });

      test('each category has required fields', () {
        for (final cat in SeedData.categories) {
          expect(cat['name'], isA<String>(), reason: '${cat['slug']} missing name');
          expect(cat['slug'], isA<String>(), reason: '${cat['slug']} missing slug');
          expect(cat['icon'], isA<String>(), reason: '${cat['slug']} missing icon');
          expect(cat['sortOrder'], isA<int>(), reason: '${cat['slug']} missing sortOrder');
        }
      });

      test('sortOrders are unique from 1 to 13', () {
        final orders = SeedData.categories
            .map((c) => c['sortOrder'] as int)
            .toList()
          ..sort();
        expect(orders, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13]);
      });

      test('contains Plombier with correct data', () {
        final plombier = SeedData.categories.firstWhere(
          (c) => c['slug'] == 'plombier',
        );
        expect(plombier['name'], 'Plombier');
        expect(plombier['icon'], 'plumbing');
        expect(plombier['sortOrder'], 1);
      });

      test('contains Électricien with correct data', () {
        final electricien = SeedData.categories.firstWhere(
          (c) => c['slug'] == 'electricien',
        );
        expect(electricien['name'], 'Électricien');
        expect(electricien['icon'], 'electrical');
        expect(electricien['sortOrder'], 2);
      });

      test('all slugs match migrations', () {
        final expectedSlugs = [
          'plombier', 'electricien', 'macon', 'menuisier', 'peintre',
          'serrurier', 'climaticien', 'jardinier', 'mecanicien',
          'technicien_electromenager', 'tapissier', 'vitrier', 'etancheur',
        ];
        final slugs = SeedData.categories
            .map((c) => c['slug'] as String)
            .toList();
        expect(slugs, equals(expectedSlugs));
      });
    });

    group('zones', () {
      test('has exactly 20 zones', () {
        expect(SeedData.zones.length, 20);
      });

      test('each zone has required fields', () {
        for (final zone in SeedData.zones) {
          expect(zone['name'], isA<String>(),
              reason: 'Zone missing name');
          expect(zone['type'], isA<String>(),
              reason: '${zone['name']} missing type');
          expect(zone['latitude'], isA<double>(),
              reason: '${zone['name']} missing latitude');
          expect(zone['longitude'], isA<double>(),
              reason: '${zone['name']} missing longitude');
        }
      });

      test('all zones are commune type', () {
        for (final zone in SeedData.zones) {
          expect(zone['type'], 'commune',
              reason: '${zone['name']} should be commune');
        }
      });

      test('contains Plateau with correct coordinates', () {
        final plateau = SeedData.zones.firstWhere(
          (z) => z['name'] == 'Plateau',
        );
        expect(plateau['latitude'], 14.6928);
        expect(plateau['longitude'], -17.4441);
      });

      test('contains Almadies with correct coordinates', () {
        final almadies = SeedData.zones.firstWhere(
          (z) => z['name'] == 'Almadies',
        );
        expect(almadies['latitude'], 14.7350);
        expect(almadies['longitude'], -17.5100);
      });

      test('all zone names match migrations', () {
        final expectedNames = [
          'Plateau', 'Médina', 'Fann', 'Point E', 'Almadies',
          'Ngor', 'Ouakam', 'Sacré-Cœur', 'Mermoz', 'Grand Dakar',
          'Grand Yoff', 'HLM', 'Parcelles Assainies', 'Guédiawaye',
          "Patte d'Oie", 'Colobane', 'Yoff', 'Maristes',
          'Gueule Tapée', 'Fass',
        ];
        final names = SeedData.zones
            .map((z) => z['name'] as String)
            .toList();
        expect(names, equals(expectedNames));
      });
    });
  });
}
