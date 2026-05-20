import 'dart:typed_data';

import '../../domain/entities/kyc_document.dart';
import '../../domain/repositories/kyc_repository.dart';
import '../../core/errors/app_exception.dart';
import '../datasources/remote/graphql/kyc_graphql_datasource.dart';
import '../datasources/remote/storage/nhost_storage_datasource.dart';

/// Implementation of KycRepository using GraphQL + Storage datasources.
class KycRepositoryImpl implements KycRepository {
  final KycGraphqlDatasource _graphqlDatasource;
  final NhostStorageDatasource _storageDatasource;

  KycRepositoryImpl({
    required KycGraphqlDatasource graphqlDatasource,
    required NhostStorageDatasource storageDatasource,
  })  : _graphqlDatasource = graphqlDatasource,
        _storageDatasource = storageDatasource;

  @override
  Future<KycDocument?> getCurrentKyc(String artisanId) async {
    final model = await _graphqlDatasource.getCurrentKyc(artisanId);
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

    final model = await _graphqlDatasource.submitKyc(
      artisanId: artisanId,
      idPhotoKey: idPhotoKey,
      professionalCardKey: professionalCardKey,
      selfieKey: selfieKey,
      diplomaPhotosKeys: diplomaPhotosKeys,
    );
    return model.toDomain();
  }

  /// Submit KYC with raw photo bytes — uploads all photos then creates record.
  Future<KycDocument> submitKycWithPhotos({
    required String artisanId,
    required String userId,
    required Uint8List idPhotoBytes,
    required Uint8List professionalCardBytes,
    required Uint8List selfieBytes,
    List<Uint8List>? diplomaPhotosBytes,
  }) async {
    // Upload all photos to Nhost Storage in parallel.
    final results = await Future.wait([
      _storageDatasource.uploadKycIdPhoto(bytes: idPhotoBytes, userId: userId),
      _storageDatasource.uploadKycProfessionalCard(
        bytes: professionalCardBytes,
        userId: userId,
      ),
      _storageDatasource.uploadKycSelfie(bytes: selfieBytes, userId: userId),
      ...?diplomaPhotosBytes?.asMap().entries.map(
        (e) => _storageDatasource.uploadKycDiploma(
          bytes: e.value,
          userId: userId,
          index: e.key,
        ),
      ),
    ]);

    // Extract storage keys.
    final idPhotoKey = results[0].storageKey;
    final professionalCardKey = results[1].storageKey;
    final selfieKey = results[2].storageKey;
    final diplomaKeys = diplomaPhotosBytes != null
        ? results.sublist(3).map((r) => r.storageKey).toList()
        : <String>[];

    // Submit KYC via GraphQL with storage keys.
    return submitKyc(
      artisanId: artisanId,
      idPhotoKey: idPhotoKey,
      professionalCardKey: professionalCardKey,
      selfieKey: selfieKey,
      diplomaPhotosKeys: diplomaKeys,
    );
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

    final model = await _graphqlDatasource.resubmitKyc(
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
    await _graphqlDatasource.updateKycStatus(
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
