/// KYC-specific constants for image compression and storage.
///
/// Decision D-04: JPEG, max 800px, quality 80% (~200-400KB per photo).
class KycConstants {
  KycConstants._();

  /// Maximum image dimensions (square for ID photos).
  static const int maxImageWidth = 800;
  static const int maxImageHeight = 800;

  /// JPEG quality (0-100).
  static const int jpegQuality = 80;

  /// Hard limit after compression (1MB).
  static const int maxFileSizeBytes = 1 * 1024 * 1024;

  /// Nhost Storage bucket for KYC documents.
  static const String storageBucket = 'kyc';

  /// Path pattern: kyc/{user_id}/{document_type}.jpg
  static const String storagePathPattern = 'kyc/{user_id}/{document_type}.jpg';

  /// Required document types for KYC submission.
  static const List<String> requiredDocumentTypes = [
    'id_photo',
    'professional_card',
    'selfie',
  ];

  /// Optional document type for diplomas.
  static const String optionalDocumentType = 'diploma';
}
