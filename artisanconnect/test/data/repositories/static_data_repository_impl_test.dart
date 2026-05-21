import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:artisanconnect/data/datasources/remote/graphql/static_data_graphql_datasource.dart';
import 'package:artisanconnect/data/repositories/static_data_repository_impl.dart';
import 'package:artisanconnect/domain/entities/category.dart';
import 'package:artisanconnect/domain/entities/zone.dart';
import 'package:artisanconnect/services/isar_service.dart';
import 'package:artisanconnect/data/models/zone_model.dart';
import 'package:artisanconnect/data/models/category_model.dart';

class MockStaticDataGraphqlDatasource extends Mock
    implements StaticDataGraphqlDatasource {}

class MockIsarService extends Mock implements IsarService {}

void main() {
  late MockStaticDataGraphqlDatasource mockDatasource;
  late MockIsarService mockIsarService;
  late StaticDataRepositoryImpl repository;

  setUp(() {
    mockDatasource = MockStaticDataGraphqlDatasource();
    mockIsarService = MockIsarService();
    repository = StaticDataRepositoryImpl(
      graphqlDatasource: mockDatasource,
      isarService: mockIsarService,
    );
  });

  group('getZones', () {
    test('returns seed data fallback when datasource returns empty',
        () async {
      when(() => mockIsarService.isOpen).thenReturn(false);
      when(() => mockDatasource.fetchZones())
          .thenAnswer((_) async => []);

      final zones = await repository.getZones();

      // Falls back to seed data (20 zones)
      expect(zones.length, 20);
      expect(zones[0].name, 'Plateau');
    });

    test('returns zones from datasource when available', () async {
      when(() => mockIsarService.isOpen).thenReturn(false);
      when(() => mockDatasource.fetchZones()).thenAnswer((_) async => [
        ZoneModel(id: '1', name: 'Plateau', type: 'commune',
            latitude: 14.6928, longitude: -17.4441),
        ZoneModel(id: '2', name: 'Médina', type: 'commune',
            latitude: 14.6810, longitude: -17.4530),
      ]);

      final zones = await repository.getZones();

      expect(zones.length, 2);
      expect(zones[0].name, 'Plateau');
      expect(zones[1].name, 'Médina');
    });

    test('caches results after first call', () async {
      when(() => mockIsarService.isOpen).thenReturn(false);
      when(() => mockDatasource.fetchZones())
          .thenAnswer((_) async => []);

      // First call
      await repository.getZones();

      // Second call should use cache
      final zones = await repository.getZones();
      expect(zones.length, 20);
    });
  });

  group('getCategories', () {
    test('returns seed data fallback when datasource returns empty',
        () async {
      when(() => mockIsarService.isOpen).thenReturn(false);
      when(() => mockDatasource.fetchCategories())
          .thenAnswer((_) async => []);

      final categories = await repository.getCategories();

      // Falls back to seed data (13 categories)
      expect(categories.length, 13);
      expect(categories[0].name, 'Plombier');
    });

    test('returns categories from datasource when available',
        () async {
      when(() => mockIsarService.isOpen).thenReturn(false);
      when(() => mockDatasource.fetchCategories()).thenAnswer((_) async => [
        CategoryModel(id: '1', name: 'Plombier', slug: 'plombier',
            icon: 'plumbing', sortOrder: 1),
        CategoryModel(id: '2', name: 'Électricien', slug: 'electricien',
            icon: 'electrical', sortOrder: 2),
      ]);

      final categories = await repository.getCategories();

      expect(categories.length, 2);
      expect(categories[0].name, 'Plombier');
      expect(categories[1].name, 'Électricien');
    });
  });

  group('seedIfEmpty', () {
    test('pre-warms in-memory cache from seed data', () async {
      when(() => mockIsarService.isOpen).thenReturn(false);
      when(() => mockDatasource.fetchZones())
          .thenAnswer((_) async => []);
      when(() => mockDatasource.fetchCategories())
          .thenAnswer((_) async => []);

      await repository.seedIfEmpty();

      // Subsequent calls should return cached data
      expect((await repository.getZones()).length, 20);
      expect((await repository.getCategories()).length, 13);
    });
  });
}
