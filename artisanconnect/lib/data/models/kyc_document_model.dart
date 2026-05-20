import '../../domain/entities/kyc_document.dart';

/// Data model for kyc_documents table.
/// Maps snake_case GraphQL response keys to camelCase Dart fields.
class KycDocumentModel extends KycDocument {
  const KycDocumentModel({
    required super.id,
    required super.artisanId,
    super.idPhotoKey,
    super.professionalCardKey,
    super.selfieKey,
    super.diplomaPhotosKeys = const [],
    super.reviewNotes,
    super.reviewedBy,
    super.reviewedAt,
    super.status = KycStatus.pending,
    super.rejectionReason,
    required super.createdAt,
    required super.updatedAt,
  });

  /// Parse from GraphQL response (snake_case keys from Hasura).
  factory KycDocumentModel.fromJson(Map<String, dynamic> json) {
    // Parse diploma_photos_keys JSONB array
    final diplomaPhotosKeys = _parseStringList(json['diploma_photos_keys']);

    // Parse status enum from string
    final status = _parseKycStatus(json['status'] as String?);

    return KycDocumentModel(
      id: json['id'] as String? ?? '',
      artisanId: json['artisan_id'] as String? ?? '',
      idPhotoKey: json['id_photo_key'] as String?,
      professionalCardKey: json['professional_card_key'] as String?,
      selfieKey: json['selfie_key'] as String?,
      diplomaPhotosKeys: diplomaPhotosKeys,
      reviewNotes: json['review_notes'] as String?,
      reviewedBy: json['reviewed_by'] as String?,
      reviewedAt: _parseDateTime(json['reviewed_at']),
      status: status,
      rejectionReason: json['rejection_reason'] as String?,
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(json['updated_at']) ?? DateTime.now(),
    );
  }

  /// Serialize to JSON for GraphQL mutation (insert_kyc_documents).
  Map<String, dynamic> toJson() {
    return {
      'artisan_id': artisanId,
      if (idPhotoKey != null) 'id_photo_key': idPhotoKey,
      if (professionalCardKey != null)
        'professional_card_key': professionalCardKey,
      if (selfieKey != null) 'selfie_key': selfieKey,
      'diploma_photos_keys': diplomaPhotosKeys,
    };
  }

  /// Create from domain entity.
  factory KycDocumentModel.fromEntity(KycDocument entity) {
    return KycDocumentModel(
      id: entity.id,
      artisanId: entity.artisanId,
      idPhotoKey: entity.idPhotoKey,
      professionalCardKey: entity.professionalCardKey,
      selfieKey: entity.selfieKey,
      diplomaPhotosKeys: entity.diplomaPhotosKeys,
      reviewNotes: entity.reviewNotes,
      reviewedBy: entity.reviewedBy,
      reviewedAt: entity.reviewedAt,
      status: entity.status,
      rejectionReason: entity.rejectionReason,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Convert to domain entity.
  KycDocument toDomain() {
    return KycDocument(
      id: id,
      artisanId: artisanId,
      idPhotoKey: idPhotoKey,
      professionalCardKey: professionalCardKey,
      selfieKey: selfieKey,
      diplomaPhotosKeys: diplomaPhotosKeys,
      reviewNotes: reviewNotes,
      reviewedBy: reviewedBy,
      reviewedAt: reviewedAt,
      status: status,
      rejectionReason: rejectionReason,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // --- Helpers ---

  static KycStatus _parseKycStatus(String? value) {
    switch (value) {
      case 'approved':
        return KycStatus.approved;
      case 'rejected':
        return KycStatus.rejected;
      case 'pending':
      default:
        return KycStatus.pending;
    }
  }

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      try {
        final cleaned = value.replaceAll(RegExp(r'[\[\]"]'), '');
        if (cleaned.isEmpty) return [];
        return cleaned.split(',').map((e) => e.trim()).toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.parse(value);
    return null;
  }
}
