import 'package:dio/dio.dart';
import '../models/catalog_models.dart';
import '../core/api_exceptions.dart';

abstract interface class CatalogRepository {
  Future<PageResult<EnergyDrink>> findDrinks(CatalogQuery query);
  Future<PageResult<Brand>> findBrands(CatalogQuery query);
  Future<void> softDeleteDrink(int id);
  Future<void> restoreDrink(int id);
  Future<void> hardDeleteDrink(int id);
  Future<int> deleteManyDrinks(List<int> ids);
  Future<EnergyDrink> createDrink(EnergyDrink drink);
  Future<EnergyDrink> updateDrink(EnergyDrink drink);
  Future<EnergyDrink?> findDrinkById(int id);
}

class ApiCatalogRepository implements CatalogRepository {
  final Dio dio;
  CancelToken? _searchCancel;
  ApiCatalogRepository(this.dio);
  Map<String, dynamic> _map(dynamic x) => Map<String, dynamic>.from(x as Map);
  PageResult<T> _page<T>(
    dynamic body,
    T Function(Map<String, dynamic>) parse,
    CatalogQuery q,
  ) {
    final data = _map(body);
    final raw = data['items'] is List ? data['items'] as List : const [];
    return PageResult(
      items: raw
          .whereType<Map>()
          .map((x) => parse(Map<String, dynamic>.from(x)))
          .toList(),
      page: (data['page'] as num?)?.toInt() ?? q.page,
      size:
          (data['size'] as num?)?.toInt() ??
          (data['perPage'] as num?)?.toInt() ??
          q.size,
      total:
          (data['total'] as num?)?.toInt() ??
          (data['totalItems'] as num?)?.toInt() ??
          0,
    );
  }

  Map<String, dynamic> _params(CatalogQuery q) => {
    if (q.search.trim().isNotEmpty) 'search': q.search.trim(),
    if (q.category != null) 'category': q.category,
    if (q.brand != null) 'brand': q.brand,
    if (q.yearFrom != null) 'yearFrom': q.yearFrom,
    if (q.yearTo != null) 'yearTo': q.yearTo,
    'sort': '${q.sort},${q.ascending ? 'asc' : 'desc'}',
    'page': q.page,
    'size': q.size,
    if (q.includeDeleted) 'includeDeleted': true,
  };
  @override
  Future<PageResult<EnergyDrink>> findDrinks(CatalogQuery q) => guard(() async {
    _searchCancel?.cancel('устаревший запрос');
    final token = _searchCancel = CancelToken();
    final r = await dio.get(
      '/drinks',
      queryParameters: _params(q),
      cancelToken: token,
    );
    return _page(r.data, EnergyDrink.fromJson, q);
  });
  @override
  Future<PageResult<Brand>> findBrands(CatalogQuery q) => guard(() async {
    final r = await dio.get(
      '/collections/brands/records',
      queryParameters: {'page': q.page, 'perPage': q.size, 'sort': 'legacyId'},
    );
    return _page(
      r.data,
      (j) => Brand(
        id: (j['legacyId'] as num?)?.toInt() ?? int.tryParse('${j['id']}') ?? 0,
        name: (j['name'] as String?) ?? '',
        country: (j['country'] as String?) ?? '',
        founded: (j['founded'] as num?)?.toInt() ?? 0,
        products: (j['products'] as num?)?.toInt() ?? 0,
        deletedAt: j['deletedAt'] == null
            ? null
            : DateTime.tryParse(j['deletedAt'] as String),
      ),
      q,
    );
  });
  @override
  Future<EnergyDrink> createDrink(EnergyDrink d) => guard(() async {
    final r = await dio.post('/drinks', data: d.toJson());
    return EnergyDrink.fromJson(_map(r.data));
  });
  @override
  Future<EnergyDrink> updateDrink(EnergyDrink d) => guard(() async {
    final r = await dio.put('/drinks/${d.id}', data: d.toJson());
    return EnergyDrink.fromJson(_map(r.data));
  });
  @override
  Future<EnergyDrink?> findDrinkById(int id) => guard(() async {
    final r = await dio.get('/drinks/$id');
    return EnergyDrink.fromJson(_map(r.data));
  });
  @override
  Future<void> softDeleteDrink(int id) => guard(() async {
    await dio.delete('/drinks/$id');
  });
  @override
  Future<void> restoreDrink(int id) => guard(() async {
    await dio.post('/drinks/$id/restore');
  });
  @override
  Future<void> hardDeleteDrink(int id) => guard(() async {
    await dio.delete('/drinks/$id', queryParameters: {'hard': true});
  });
  @override
  Future<int> deleteManyDrinks(List<int> ids) => guard(() async {
    final r = await dio.post('/drinks/bulk-delete', data: {'ids': ids});
    return (_map(r.data)['deleted'] as num?)?.toInt() ?? 0;
  });
}
