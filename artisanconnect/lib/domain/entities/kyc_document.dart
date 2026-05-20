/// KYC status enum — matches kyc_documents.status CHECK constraint.
enum KycStatus { pending, approved, rejected }

/// Domain entity for KYC document submission.
///
/// Mirrors the `kyc_documents` Postgres table exactly.
class KycDocument {
  final String id;
  final String artisanId;
  final String? idPhotoKey;
  final String? professionalCardKey;
  final String? selfieKey;
  final List<String> diplomaPhotosKeys;
  final String? reviewNotes;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final KycStatus status;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  const KycDocument({
    required this.id,
    required this.artisanId,
    this.idPhotoKey,
    this.professionalCardKey,
    this.selfieKey,
    this.diplomaPhotosKeys = const [],
    this.reviewNotes,
    this.reviewedBy,
    this.reviewedAt,
    this.status = KycStatus.pending,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Returns true when status is rejected — allows resubmission.
  bool get canResubmit => status == KycStatus.rejected;

  /// Returns true when all 3 required photo keys are set.
  bool get isSubmitted =>
      idPhotoKey != null &&
      professionalCardKey != null &&
      selfieKey != null;

  KycDocument copyWith({
    String? id,
    String? artisanId,
    String? idPhotoKey,
    String? professionalCardKey,
    String? selfieKey,
    List<String>? diplomaPhotosKeys,
    String? reviewNotes,
    String? reviewedBy,
    DateTime? reviewedAt,
    KycStatus? status,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return KycDocument(
      id: id ?? this.id,
      artisanId: artisanId ?? this.artisanId,
      idPhotoKey: idPhotoKey ?? this.idPhotoKey,
      professionalCardKey: professionalCardKey ?? this.professionalCardKey,
      selfieKey: selfieKey ?? this.selfieKey,
      diplomaPhotosKeys: diplomaPhotosKeys ?? this.diplomaPhotosKeys,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'KycDocument(id: $id, artisanId: $artisanId, status: $status, '
        'isSubmitted: $isSubmitted)';
  }
}
