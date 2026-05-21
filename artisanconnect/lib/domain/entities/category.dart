/// Domain entity for a service category (e.g. Plombier, Électricien).
///
/// Mirrors the `categories` Postgres table: id, name, slug, icon,
/// description, sort_order, is_active. Used for displaying service types.
class Category {
  final String id;
  final String name;
  final String slug;
  final String icon;
  final String? description;
  final int sortOrder;
  final bool isActive;

  const Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.icon,
    this.description,
    this.sortOrder = 0,
    this.isActive = true,
  });

  /// Copy with optional field overrides.
  Category copyWith({
    String? id,
    String? name,
    String? slug,
    String? icon,
    String? description,
    int? sortOrder,
    bool? isActive,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      icon: icon ?? this.icon,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() {
    return 'Category(id: $id, name: $name, slug: $slug)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && id == other.id && slug == other.slug;

  @override
  int get hashCode => id.hashCode ^ slug.hashCode;
}
