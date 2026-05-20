import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;

import '../../../../core/errors/app_exception.dart';
import '../../../datasources/remote/graphql_client.dart';
import '../../../models/kyc_document_model.dart';

/// GraphQL datasource for KYC document operations.
///
/// Executes queries and mutations against Nhost Hasura using exact
/// snake_case column names from migrations/001_core_schema.sql.
class KycGraphqlDatasource {
  final GraphqlClient _graphql;

  KycGraphqlDatasource(nhost_auth.NhostClient nhost)
      : _graphql = GraphqlClient(nhost: nhost);

  /// Get the most recent KYC submission for an artisan.
  /// Returns null if no KYC has been submitted.
  Future<KycDocumentModel?> getCurrentKyc(String artisanId) async {
    const query = r'''
      query GetCurrentKyc($artisanId: uuid!) {
        kyc_documents(
          where: { artisan_id: { _eq: $artisanId } }
          order_by: { created_at: desc }
          limit: 1
        ) {
          id
          artisan_id
          id_photo_key
          professional_card_key
          selfie_key
          diploma_photos_keys
          status
          rejection_reason
          review_notes
          reviewed_by
          reviewed_at
          created_at
          updated_at
        }
      }
    ''';

    final data = await _graphql.request(
      query,
      variables: {'artisanId': artisanId},
    );

    final docs = data['kyc_documents'] as List<dynamic>?;
    if (docs == null || docs.isEmpty) return null;

    return KycDocumentModel.fromJson(docs.first as Map<String, dynamic>);
  }

  /// Submit a new KYC with all 3 required photos.
  Future<KycDocumentModel> submitKyc({
    required String artisanId,
    required String idPhotoKey,
    required String professionalCardKey,
    required String selfieKey,
    List<String>? diplomaPhotosKeys,
  }) async {
    const mutation = r'''
      mutation SubmitKyc($input: kyc_documents_insert_input!) {
        insert_kyc_documents_one(object: $input) {
          id
          artisan_id
          id_photo_key
          professional_card_key
          selfie_key
          diploma_photos_keys
          status
          rejection_reason
          created_at
          updated_at
        }
      }
    ''';

    final data = await _graphql.request(
      mutation,
      variables: {
        'input': {
          'artisan_id': artisanId,
          'id_photo_key': idPhotoKey,
          'professional_card_key': professionalCardKey,
          'selfie_key': selfieKey,
          'diploma_photos_keys': diplomaPhotosKeys ?? [],
          'status': 'pending',
        },
      },
    );

    final doc = data['insert_kyc_documents_one'] as Map<String, dynamic>;
    return KycDocumentModel.fromJson(doc);
  }

  /// Resubmit KYC with new photo keys (after rejection).
  /// Resets status to pending.
  Future<KycDocumentModel> resubmitKyc({
    required String kycId,
    required String idPhotoKey,
    required String professionalCardKey,
    required String selfieKey,
    List<String>? diplomaPhotosKeys,
  }) async {
    const mutation = r'''
      mutation ResubmitKyc(
        $kycId: uuid!,
        $idPhotoKey: String!,
        $professionalCardKey: String!,
        $selfieKey: String!,
        $diplomaPhotosKeys: jsonb!,
        $status: String!
      ) {
        update_kyc_documents_by_pk(
          pk_columns: { id: $kycId },
          _set: {
            id_photo_key: $idPhotoKey,
            professional_card_key: $professionalCardKey,
            selfie_key: $selfieKey,
            diploma_photos_keys: $diplomaPhotosKeys,
            status: $status,
            rejection_reason: null
          }
        ) {
          id
          artisan_id
          id_photo_key
          professional_card_key
          selfie_key
          diploma_photos_keys
          status
          rejection_reason
          created_at
          updated_at
        }
      }
    ''';

    final data = await _graphql.request(
      mutation,
      variables: {
        'kycId': kycId,
        'idPhotoKey': idPhotoKey,
        'professionalCardKey': professionalCardKey,
        'selfieKey': selfieKey,
        'diplomaPhotosKeys': diplomaPhotosKeys ?? [],
        'status': 'pending',
      },
    );

    final doc = data['update_kyc_documents_by_pk'] as Map<String, dynamic>?;
    if (doc == null) {
      throw NotFoundException('KYC document not found: $kycId');
    }
    return KycDocumentModel.fromJson(doc);
  }

  /// Update KYC status (primarily for admin use).
  Future<void> updateKycStatus({
    required String kycId,
    required String status,
    String? rejectionReason,
  }) async {
    final setFields = <String, dynamic>{
      'status': status,
    };
    if (rejectionReason != null) {
      setFields['rejection_reason'] = rejectionReason;
    }
    if (status == 'approved' || status == 'rejected') {
      setFields['reviewed_at'] = 'now()';
    }

    const mutation = r'''
      mutation UpdateKycStatus(
        $kycId: uuid!,
        $_set: kyc_documents_set_input!
      ) {
        update_kyc_documents_by_pk(
          pk_columns: { id: $kycId },
          _set: $_set
        ) {
          id
        }
      }
    ''';

    await _graphql.request(
      mutation,
      variables: {
        'kycId': kycId,
        '_set': setFields,
      },
    );
  }
}
