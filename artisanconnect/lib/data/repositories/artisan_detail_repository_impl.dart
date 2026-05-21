import '../../domain/entities/artisan_detail.dart';
import '../../domain/repositories/artisan_detail_repository.dart';
import '../datasources/remote/graphql/artisan_detail_datasource.dart';

/// Implementation of ArtisanDetailRepository using GraphQL datasource.
class ArtisanDetailRepositoryImpl implements ArtisanDetailRepository {
  final ArtisanDetailDatasource _datasource;

  ArtisanDetailRepositoryImpl({required ArtisanDetailDatasource datasource})
      : _datasource = datasource;

  @override
  Future<ArtisanDetail?> getArtisanDetail(String artisanId) async {
    return await _datasource.getArtisanDetail(artisanId);
  }
}
