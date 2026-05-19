/// Validates a Senegal phone number.
/// Accepts formats: "+221771234567", "771234567", "0771234567"
/// Returns null if valid, error string if invalid.
String? validatePhone(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Numéro de téléphone requis';
  }

  final cleaned = value.trim().replaceAll(RegExp(r'\s'), '');

  // +221 followed by 9 digits
  if (RegExp(r'^\+221\d{9}$').hasMatch(cleaned)) return null;
  // 0 followed by 9 digits
  if (RegExp(r'^0\d{9}$').hasMatch(cleaned)) return null;
  // 9 digits directly (e.g., 771234567)
  if (RegExp(r'^\d{9}$').hasMatch(cleaned)) return null;

  return 'Numéro de téléphone invalide';
}

/// Validates a name field.
/// Non-empty, 2-50 characters, letters/spaces/hyphens only.
String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Nom requis (2-50 caractères)';
  }

  final trimmed = value.trim();
  if (trimmed.length < 2 || trimmed.length > 50) {
    return 'Nom requis (2-50 caractères)';
  }

  if (!RegExp(r"^[a-zA-ZÀ-ÿ\s'-]+$").hasMatch(trimmed)) {
    return 'Nom invalide (lettres, espaces et tirets uniquement)';
  }

  return null;
}

/// Generic required field validation.
String? validateRequired(String? value, String fieldName) {
  if (value == null || value.trim().isEmpty) {
    return '$fieldName requis';
  }
  return null;
}
