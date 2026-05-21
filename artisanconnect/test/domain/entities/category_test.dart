import 'package:flutter_test/flutter_test.dart';
import 'package:artisanconnect/domain/entities/category.dart';

void main() {
  group('Category', () {
    test('creates with all required fields', () {
      const category = Category(
        id: 'uuid-1',
        name: 'Plombier',
        slug: 'plombier',
        icon: 'plumbing',
        description: 'Installation et réparation de plomberie',
        sortOrder: 1,
        isActive: true,
      );

      expect(category.id, 'uuid-1');
      expect(category.name, 'Plombier');
      expect(category.slug, 'plombier');
      expect(category.icon, 'plumbing');
      expect(category.description, 'Installation et réparation de plomberie');
      expect(category.sortOrder, 1);
      expect(category.isActive, isTrue);
    });

    test('defaults isActive to true and description to null', () {
      const category = Category(
        id: 'uuid-2',
        name: 'Électricien',
        slug: 'electricien',
        icon: 'electrical',
        sortOrder: 2,
      );

      expect(category.isActive, isTrue);
      expect(category.description, isNull);
    });

    test('copyWith updates only specified fields', () {
      const category = Category(
        id: 'uuid-1',
        name: 'Plombier',
        slug: 'plombier',
        icon: 'plumbing',
        sortOrder: 1,
      );

      final updated = category.copyWith(sortOrder: 5, icon: 'paint');
      expect(updated.id, 'uuid-1');
      expect(updated.name, 'Plombier');
      expect(updated.sortOrder, 5);
      expect(updated.icon, 'paint');
    });
  });
}
