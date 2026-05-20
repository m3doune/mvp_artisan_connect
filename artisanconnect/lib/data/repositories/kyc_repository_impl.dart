import '../../domain/entities/kyc_document.dart';
import '../../domain/repositories/kyc_repository.dart';
import '../../core/errors/app_exception.dart';
import '../datasources/remote/graphql/kyc_graphql_datasource.dart';

/// Implementation of KycRepository using GraphQL datasource.
class KycRepositoryImpl implements KycRepository {
  final KycGraphqlDatasource _datasource;

  KycRepositoryImpl({required KycGraphqlDatasource datasource})
      : _datasource = datasource;

  @override
  Future<KycDocument?> getCurrentKyc(String artisanId) async {
    final model = await _datasource.getCurrentKyc(artisanId);
    return model?.toDomain();
  }

  @override
  Future<KycDocument> submitKyc({
    required String artisanId,
    required String idPhotoKey,
    required String professionalCardKey,
    required String selfieKey,
    List<String>? diplomaPhotosKeys,
  }) async {
    _validatePhotoKeys(
      idPhotoKey: idPhotoKey,
      professionalCardKey: professionalCardKey,
      selfieKey: selfieKey,
    );

    final model = await _datasource.submitKyc(
      artisanId: artisanId,
      idPhotoKey: idPhotoKey,
      professionalCardKey: professionalCardKey,
      selfieKey: selfieKey,
      diplomaPhotosKeys: diplomaPhotosKeys,
    );
    return model.toDomain();
  }

  @override
  Future<KycDocument> resubmitKyc({
    required String kycId,
    required String idPhotoKey,
    required String professionalCardKey,
    required String selfieKey,
    List<String>? diplomaPhotosKeys,
  }) async {
    _validatePhotoKeys(
      idPhotoKey: idPhotoKey,
      professionalCardKey: professionalCardKey,
      selfieKey: selfieKey,
    );

    final model = await _datasource.resubmitKyc(
      kycId: kycId,
      idPhotoKey: idPhotoKey,
      professionalCardKey: professionalCardKey,
      selfieKey: selfieKey,
      diplomaPhotosKeys: diplomaPhotosKeys,
    );
    return model.toDomain();
  }

  @override
  Future<void> updateKycStatus({
    required String kycId,
    required KycStatus status,
    String? rejectionReason,
  }) async {
    await _datasource.updateKycStatus(
      kycId: kycId,
      status: _statusToString(status),
      rejectionReason: rejectionReason,
    );
  }

  // --- Validation ---

  void _validatePhotoKeys({
    required String idPhotoKey,
    required String professionalCardKey,
    required String selfieKey,
  }) {
    if (idPhotoKey.isEmpty) {
      throw const ValidationException("La photo d'identité est requise");
    }
    if (professionalCardKey.isEmpty) {
      throw const ValidationException('La photo de la carte professionnelle est requise');
    }
    if (selfieKey.isEmpty) {
      throw const ValidationException('Le selfie est requis');
    }
  }

  String _statusToString(KycStatus status) {
    switch (status) {
      case KycStatus.pending:
        return 'pending';
      case KycStatus.approved:
        return 'approved';
      case KycStatus.rejected:
        return 'rejected';
    }
  }
}
