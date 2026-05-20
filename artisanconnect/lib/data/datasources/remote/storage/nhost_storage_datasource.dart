import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;
import 'package:nhost_storage_dart/nhost_storage_dart.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/constants.dart';

/// Result of a file upload to Nhost Storage.
class UploadResult {
  final String storageKey;
  final String fileUrl;

  const UploadResult({
    required this.storageKey,
    required this.fileUrl,
  });
}

/// Nhost Storage SDK wrapper for file uploads.
///
/// Handles uploading KYC photos to Nhost Storage and tracking
/// metadata in the uploads table via GraphQL.
class NhostStorageDatasource {
  final nhost_auth.NhostClient _nhost;

  NhostStorageDatasource(this._nhost);

  /// Upload a file to Nhost Storage and track metadata in uploads table.
  Future<UploadResult> uploadFile({
    required String bucket,
    required String path,
    required Uint8List fileBytes,
    required String mimeType,
    required String purpose,
    required String userId,
  }) async {
    // Validate file size before upload.
    if (fileBytes.length > KycConstants.maxFileSizeBytes) {
      throw const ValidationException(
        'File exceeds maximum size of 1MB',
      );
    }

    // Upload to Nhost Storage via SDK.
    final results = await _nhost.storage.uploadFiles(
      files: [
        FileData(
          fileBytes,
          filename: path.split('/').last,
          contentType: mimeType,
        ),
      ],
      bucketId: bucket,
      metadataList: [
        UploadFileMetadata(
          id: path,
          name: path.split('/').last,
          metadata: {
            'purpose': purpose,
            'user_id': userId,
            'mime_type': mimeType,
          },
        ),
      ],
    );

    if (results.isEmpty) {
      throw const AppException(
        'Storage upload returned no results',
        code: 'STORAGE_ERROR',
      );
    }

    final storageKey = results.first.id;

    // Insert metadata into uploads table via GraphQL.
    await _trackUpload(
      userId: userId,
      bucket: bucket,
      storageKey: storageKey,
      mimeType: mimeType,
      sizeBytes: fileBytes.length,
      purpose: purpose,
    );

    // Build public URL from storage base URL.
    final fileUrl = _buildPublicUrl(bucket: bucket, fileId: storageKey);

    return UploadResult(
      storageKey: storageKey,
      fileUrl: fileUrl,
    );
  }

  /// Build a public URL for a file in Nhost Storage.
  String _buildPublicUrl({required String bucket, required String fileId}) {
    // Nhost public URL pattern: {storageUrl}/files/{bucket}/{fileId}
    final storageUrl = _nhost.serviceUrls?.storageUrl ?? '';
    return '$storageUrl/files/$bucket/$fileId';
  }

  /// Track upload metadata in the uploads table via GraphQL mutation.
  Future<void> _trackUpload({
    required String userId,
    required String bucket,
    required String storageKey,
    required String mimeType,
    required int sizeBytes,
    required String purpose,
  }) async {
    const mutation = r'''
      mutation InsertUpload($input: uploads_insert_input!) {
        insert_uploads_one(object: $input) {
          id
          storage_key
        }
      }
    ''';

    final url = Uri.parse(_nhost.gqlEndpointUrl);
    final accessToken = _nhost.auth.accessToken;

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (accessToken != null) 'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({
        'query': mutation,
        'variables': {
          'input': {
            'user_id': userId,
            'bucket': bucket,
            'storage_key': storageKey,
            'mime_type': mimeType,
            'size_bytes': sizeBytes,
            'purpose': purpose,
          },
        },
      }),
    );

    if (response.statusCode >= 400) {
      throw NetworkException(
        'GraphQL upload tracking failed: ${response.statusCode}',
        code: 'HTTP_${response.statusCode}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final errors = body['errors'] as List<dynamic>?;
    if (errors != null && errors.isNotEmpty) {
      throw AppException(
        errors.first['message'] as String? ?? 'GraphQL error',
        code: 'GRAPHQL_ERROR',
      );
    }
  }

  /// Upload KYC ID photo.
  Future<UploadResult> uploadKycIdPhoto({
    required Uint8List bytes,
    required String userId,
  }) {
    return uploadFile(
      bucket: KycConstants.storageBucket,
      path: 'kyc/$userId/id_photo.jpg',
      fileBytes: bytes,
      mimeType: 'image/jpeg',
      purpose: 'kyc_id',
      userId: userId,
    );
  }

  /// Upload KYC professional card photo.
  Future<UploadResult> uploadKycProfessionalCard({
    required Uint8List bytes,
    required String userId,
  }) {
    return uploadFile(
      bucket: KycConstants.storageBucket,
      path: 'kyc/$userId/professional_card.jpg',
      fileBytes: bytes,
      mimeType: 'image/jpeg',
      purpose: 'kyc_card',
      userId: userId,
    );
  }

  /// Upload KYC selfie photo.
  Future<UploadResult> uploadKycSelfie({
    required Uint8List bytes,
    required String userId,
  }) {
    return uploadFile(
      bucket: KycConstants.storageBucket,
      path: 'kyc/$userId/selfie.jpg',
      fileBytes: bytes,
      mimeType: 'image/jpeg',
      purpose: 'kyc_selfie',
      userId: userId,
    );
  }

  /// Upload KYC diploma photo.
  Future<UploadResult> uploadKycDiploma({
    required Uint8List bytes,
    required String userId,
    required int index,
  }) {
    return uploadFile(
      bucket: KycConstants.storageBucket,
      path: 'kyc/$userId/diploma_$index.jpg',
      fileBytes: bytes,
      mimeType: 'image/jpeg',
      purpose: 'kyc_diploma',
      userId: userId,
    );
  }
}
