/// User role enum — defaults to 'customer' per D-03.
enum UserRole {
  customer,
  artisan;

  /// Parse from JSON string (lowercase). Defaults to customer on unknown values.
  static UserRole fromJson(String? value) {
    if (value == null) return customer;
    try {
      return UserRole.values.byName(value);
    } catch (_) {
      return customer;
    }
  }

  /// Serialize to JSON string (lowercase).
  String toJson() => name;
}
