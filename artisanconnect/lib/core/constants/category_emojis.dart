/// Emoji mapping for categories on the Home screen grid.
///
/// Matches the 13 seeded categories from migrations/002_seed_data.sql.
/// Each slug maps to an emoji string for display in CategoryGridItem.
class CategoryEmojis {
  CategoryEmojis._();

  static const Map<String, String> emojiMap = {
    'plombier': '🔧',
    'electricien': '⚡',
    'macon': '🧱',
    'menuisier': '🪚',
    'peintre': '🎨',
    'serrurier': '🔑',
    'climaticien': '❄️',
    'jardinier': '🌿',
    'mecanicien': '🔧',
    'technicien_electromenager': '🏠',
    'tapissier': '🪑',
    'vitrier': '🪟',
    'etancheur': '💧',
  };

  /// Returns the emoji for a given category slug, or a fallback emoji.
  static String getEmoji(String slug) {
    return emojiMap[slug] ?? '🛠️';
  }
}
