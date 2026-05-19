import 'package:nhost_flutter_auth/nhost_flutter_auth.dart' as nhost_auth;
import 'package:nhost_sdk/nhost_sdk.dart' as nhost;

import '../../domain/entities/user.dart' as domain;
import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_remote_datasource.dart';

/// Implementation of AuthRepository.
/// Delegates to AuthRemoteDatasource for Google Sign-In + Nhost auth.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _datasource;

  AuthRepositoryImpl({
    required nhost_auth.NhostClient nhost,
    String? googleServerClientId,
  }) : _datasource = AuthRemoteDatasource(
          nhost: nhost,
          serverClientId: googleServerClientId,
        );

  @override
  Future<domain.User?> signInWithGoogle() async {
    final nhostUser = await _datasource.signIn();
    return _mapToDomain(nhostUser);
  }

  @override
  Future<void> signOut() async {
    await _datasource.signOut();
  }

  @override
  Stream<domain.User?> authStateChanges() {
    return _datasource.authStateChanges().map((nhostUser) {
      if (nhostUser == null) return null;
      return _mapToDomain(nhostUser);
    });
  }

  @override
  Future<domain.User?> getCurrentUser() async {
    final nhostUser = _datasource.getCurrentUser();
    if (nhostUser == null) return null;
    return _mapToDomain(nhostUser);
  }

  /// Map Nhost SDK user to domain User entity.
  domain.User _mapToDomain(nhost.User nhostUser) {
    return domain.User(
      id: nhostUser.id,
      email: nhostUser.email ?? '',
    );
  }
}
