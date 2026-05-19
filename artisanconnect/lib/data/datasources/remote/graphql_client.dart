import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;

import '../../../core/errors/app_exception.dart';

/// Wrapper around Nhost GraphQL endpoint.
/// Makes HTTP POST requests to the Hasura GraphQL endpoint with auth headers.
class GraphqlClient {
  final nhost_auth.NhostClient _nhost;

  GraphqlClient({required nhost_auth.NhostClient nhost}) : _nhost = nhost;

  /// Execute a GraphQL query or mutation.
  /// Returns the response data map on success.
  /// Throws AppException on errors.
  Future<Map<String, dynamic>> request(
    String operation, {
    Map<String, dynamic>? variables,
  }) async {
    final url = Uri.parse(_nhost.gqlEndpointUrl);
    final accessToken = _nhost.auth.accessToken;

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (accessToken != null) 'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({
        'query': operation,
        if (variables != null) 'variables': variables,
      }),
    );

    if (response.statusCode >= 400) {
      throw NetworkException(
        'GraphQL request failed: ${response.statusCode}',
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

    return body['data'] as Map<String, dynamic>? ?? {};
  }
}
