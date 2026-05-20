import '../entities/kyc_document.dart';

/// Abstract repository interface for KYC document operations.
///
/// The presentation layer depends on this abstraction.
/// Implementation uses GraphQL against Nhost Hasura.
abstract class KycRepository {
  /// Get the most recent KYC submission for an artisan.
  /// Returns null if no KYC has been submitted.
  Future<KycDocument?> getCurrentKyc(String artisanId);

  /// Submit a new KYC with all 3 required photos.
  /// Validates: all 3 photo keys non-null, artisanId non-empty.
  /// Throws ValidationException if validation fails.
  Future<KycDocument> submitKyc({
    required String artisanId,
    required String idPhotoKey,
    required String professionalCardKey,
    required String selfieKey,
    List<String>? diplomaPhotosKeys,
  });

  /// Resubmit KYC with new photo keys (after rejection).
  /// Validates: same as submitKyc, plus kycId must exist.
  /// Resets status to pending.
  Future<KycDocument> resubmitKyc({
    required String kycId,
    required String idPhotoKey,
    required String professionalCardKey,
    required String selfieKey,
    List<String>? diplomaPhotosKeys,
  });

  /// Update KYC status (primarily for admin use via Forest Admin).
  /// The Flutter app reads status changes via GraphQL subscriptions.
  Future<void> updateKycStatus({
    required String kycId,
    required KycStatus status,
    String? rejectionReason,
  });
}
