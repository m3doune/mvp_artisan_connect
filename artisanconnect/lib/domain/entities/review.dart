/// Domain entity for a review with optional artisan response.
///
/// Mirrors the `reviews` Postgres table with nested customer profile.
/// Reviews are non-anonymous (customer name is always visible).
class Review {
  final String id;
  final String customerFirstName;
  final String customerLastName;
  final int rating;
  final List<String> tags;
  final String? comment;
  final String? artisanResponse;
  final DateTime? artisanResponseAt;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.customerFirstName,
    required this.customerLastName,
    required this.rating,
    this.tags = const [],
    this.comment,
    this.artisanResponse,
    this.artisanResponseAt,
    required this.createdAt,
  });
}
