import '../../../../core/errors/app_exception.dart';
import '../../../datasources/remote/graphql_client.dart';
import '../../../models/category_model.dart';
import '../../../models/zone_model.dart';

/// GraphQL datasource for static reference data (zones, categories).
///
/// Fetches only active records from Nhost Hasura.
/// Data is then cached in Isar for offline availability.
class StaticDataGraphqlDatasource {
  final GraphqlClient _graphql;

  StaticDataGraphqlDatasource(this._graphql);

  /// Fetch all active zones from GraphQL.
  Future<List<ZoneModel>> fetchZones() async {
    const query = r'''
      query GetActiveZones {
        zones(where: { is_active: { _eq: true } }) {
          id
          name
          type
          coordinates
          is_active
        }
      }
    ''';

    final data = await _graphql.request(query);
    final list = data['zones'] as List<dynamic>?;
    if (list == null) return [];

    return list
        .map((e) => ZoneModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetch all active categories from GraphQL.
  Future<List<CategoryModel>> fetchCategories() async {
    const query = r'''
      query GetActiveCategories {
        categories(where: { is_active: { _eq: true } }, order_by: { sort_order: asc }) {
          id
          name
          slug
          icon
          description
          sort_order
          is_active
        }
      }
    ''';

    final data = await _graphql.request(query);
    final list = data['categories'] as List<dynamic>?;
    if (list == null) return [];

    return list
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
