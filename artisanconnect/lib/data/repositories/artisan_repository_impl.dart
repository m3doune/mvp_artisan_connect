import '../../domain/entities/artisan_profile.dart';
import '../../domain/repositories/artisan_repository.dart';
import '../../core/errors/app_exception.dart';
import '../datasources/remote/graphql/artisan_graphql_datasource.dart';

/// Implementation of ArtisanRepository using GraphQL datasource.
class ArtisanRepositoryImpl implements ArtisanRepository {
  final ArtisanGraphqlDatasource _datasource;

  ArtisanRepositoryImpl({required ArtisanGraphqlDatasource datasource})
      : _datasource = datasource;

  @override
  Future<ArtisanProfile?> getProfile(String userId) async {
    final model = await _datasource.getProfile(userId);
    return model?.toDomain();
  }

  @override
  Future<ArtisanProfile> createProfile({
    required String userId,
    required String bio,
    required int yearsExperience,
    required int minDisplacementFee,
    required List<String> paymentMethods,
    required List<String> categoryIds,
    required List<String> zoneIds,
  }) async {
    _validateCreateProfile(
      bio: bio,
      yearsExperience: yearsExperience,
      minDisplacementFee: minDisplacementFee,
      paymentMethods: paymentMethods,
      categoryIds: categoryIds,
      zoneIds: zoneIds,
    );

    final model = await _datasource.createProfile(
      userId: userId,
      bio: bio,
      yearsExperience: yearsExperience,
      minDisplacementFee: minDisplacementFee,
      paymentMethods: paymentMethods,
      categoryIds: categoryIds,
      zoneIds: zoneIds,
    );
    return model.toDomain();
  }

  @override
  Future<ArtisanProfile> updateProfile({
    required String artisanId,
    String? bio,
    int? yearsExperience,
    int? minDisplacementFee,
    List<String>? paymentMethods,
    List<String>? categoryIds,
    List<String>? zoneIds,
  }) async {
    // Validate fields that are being updated
    if (bio != null) {
      if (bio.isEmpty || bio.length > 200) {
        throw const ValidationException(
          'La bio doit contenir entre 1 et 200 caractères',
        );
      }
    }
    if (yearsExperience != null && yearsExperience < 0) {
      throw const ValidationException(
        "L'expérience doit être supérieure ou égale à 0",
      );
    }
    if (minDisplacementFee != null && minDisplacementFee < 0) {
      throw const ValidationException(
        'Le frais de déplacement doit être supérieur ou égal à 0',
      );
    }
    if (categoryIds != null && categoryIds.length > 3) {
      throw const ValidationException(
        'Maximum 3 catégories autorisées',
      );
    }
    if (zoneIds != null && zoneIds.length > 3) {
      throw const ValidationException('Maximum 3 zones autorisées');
    }

    final model = await _datasource.updateProfile(
      artisanId: artisanId,
      bio: bio,
      yearsExperience: yearsExperience,
      minDisplacementFee: minDisplacementFee,
      paymentMethods: paymentMethods,
      categoryIds: categoryIds,
      zoneIds: zoneIds,
    );
    return model.toDomain();
  }

  @override
  Future<void> deleteProfile(String artisanId) async {
    await _datasource.deleteProfile(artisanId);
  }

  // --- Validation ---

  void _validateCreateProfile({
    required String bio,
    required int yearsExperience,
    required int minDisplacementFee,
    required List<String> paymentMethods,
    required List<String> categoryIds,
    required List<String> zoneIds,
  }) {
    if (bio.isEmpty || bio.length > 200) {
      throw const ValidationException(
        'La bio doit contenir entre 1 et 200 caractères',
      );
    }
    if (yearsExperience < 0) {
      throw const ValidationException(
        "L'expérience doit être supérieure ou égale à 0",
      );
    }
    if (minDisplacementFee < 0) {
      throw const ValidationException(
        'Le frais de déplacement doit être supérieur ou égal à 0',
      );
    }
    if (paymentMethods.isEmpty) {
      throw const ValidationException(
        'Au moins un moyen de paiement est requis',
      );
    }
    if (categoryIds.isEmpty || categoryIds.length > 3) {
      throw const ValidationException(
        'Veuillez sélectionner entre 1 et 3 catégories',
      );
    }
    if (zoneIds.isEmpty || zoneIds.length > 3) {
      throw const ValidationException(
        'Veuillez sélectionner entre 1 et 3 zones',
      );
    }
  }
}
