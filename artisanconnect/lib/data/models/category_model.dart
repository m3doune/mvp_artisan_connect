import '../../domain/entities/category.dart';

/// Data model for categories table.
/// Maps snake_case GraphQL response keys to camelCase Dart fields.
class CategoryModel extends Category {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.slug,
    required super.icon,
    super.description,
    super.sortOrder = 0,
    super.isActive = true,
  });

  /// Parse from GraphQL response (snake_case keys from Hasura).
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      description: json['description'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  /// Create from domain entity.
  factory CategoryModel.fromEntity(Category entity) {
    return CategoryModel(
      id: entity.id,
      name: entity.name,
      slug: entity.slug,
      icon: entity.icon,
      description: entity.description,
      sortOrder: entity.sortOrder,
      isActive: entity.isActive,
    );
  }

  /// Convert to domain entity.
  Category toDomain() {
    return Category(
      id: id,
      name: name,
      slug: slug,
      icon: icon,
      description: description,
      sortOrder: sortOrder,
      isActive: isActive,
    );
  }
}
