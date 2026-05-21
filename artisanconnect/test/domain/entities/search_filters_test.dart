import 'package:flutter_test/flutter_test.dart';
import 'package:artisanconnect/domain/entities/search_filters.dart';

void main() {
  group('SearchFilters', () {
    test('defaults page to 0 and limit to 20 (SRCH-07)', () {
      const filters = SearchFilters();
      expect(filters.page, 0);
      expect(filters.limit, 20);
      expect(filters.categorySlug, isNull);
      expect(filters.zoneName, isNull);
      expect(filters.minRating, isNull);
      expect(filters.maxFee, isNull);
      expect(filters.query, isNull);
    });

    test('creates with all filters', () {
      const filters = SearchFilters(
        categorySlug: 'plombier',
        zoneName: 'Plateau',
        minRating: 4.0,
        maxFee: 10000,
        query: 'fuite eau',
        page: 1,
        limit: 10,
      );

      expect(filters.categorySlug, 'plombier');
      expect(filters.zoneName, 'Plateau');
      expect(filters.minRating, 4.0);
      expect(filters.maxFee, 10000);
      expect(filters.query, 'fuite eau');
      expect(filters.page, 1);
      expect(filters.limit, 10);
    });

    test('copyWith overrides specified fields', () {
      const filters = SearchFilters(
        categorySlug: 'plombier',
        page: 0,
        limit: 20,
      );

      final updated = filters.copyWith(page: 2, zoneName: 'Almadies');
      expect(updated.categorySlug, 'plombier');
      expect(updated.zoneName, 'Almadies');
      expect(updated.page, 2);
      expect(updated.limit, 20);
    });

    test('offset returns page * limit', () {
      const filters = SearchFilters(page: 2, limit: 20);
      expect(filters.offset, 40);
    });

    test('offset returns 0 for default filters', () {
      const filters = SearchFilters();
      expect(filters.offset, 0);
    });
  });
}
