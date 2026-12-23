import '../../../../core/storage/local_cache_service.dart';
import '../../domain/entities/indicator_entities.dart';
import '../../domain/repositories/indicators_repository.dart';
import '../datasources/indicators_remote_datasource.dart';

class IndicatorsRepositoryImpl implements IndicatorsRepository {
  const IndicatorsRepositoryImpl({
    required this.remoteDataSource,
    required this.cacheService,
  });

  final IndicatorsRemoteDataSource remoteDataSource;
  final LocalCacheService cacheService;

  static const String _indicatorsCacheKey = 'strategic_indicators';
  static const String _tablesCacheKey = 'stat_tables';

  @override
  Future<IndicatorsResult<List<StrategicIndicator>>> getIndicators() async {
    try {
      final data = await remoteDataSource.fetchIndicators();
      await cacheService.saveJson(
        _indicatorsCacheKey,
        data.map((e) => e.toJson()).toList(),
      );
      return IndicatorsResult(data: data);
    } catch (_) {
      final cached = cacheService.readJson(_indicatorsCacheKey);
      if (cached != null && cached.data is List<dynamic>) {
        final items = (cached.data as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .map(StrategicIndicator.fromJson)
            .toList();
        return IndicatorsResult(data: items, fromCache: true);
      }
      rethrow;
    }
  }

  @override
  Future<IndicatorsResult<List<StatTableSummary>>> getTables({
    String? category,
    String? keyword,
  }) async {
    final isUnfiltered = (category == null || category == 'Semua' || category.isEmpty) &&
        (keyword == null || keyword.trim().isEmpty);
    try {
      final data = await remoteDataSource.fetchTables(
        category: category,
        keyword: keyword,
      );
      if (isUnfiltered) {
        await cacheService.saveJson(
          _tablesCacheKey,
          data.map((e) => e.toJson()).toList(),
        );
      }
      return IndicatorsResult(data: data);
    } catch (_) {
      final cached = cacheService.readJson(_tablesCacheKey);
      if (cached != null && cached.data is List<dynamic>) {
        var items = (cached.data as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .map(StatTableSummary.fromJson)
            .toList();
        if (category != null && category.isNotEmpty && category != 'Semua') {
          items = items
              .where((t) => t.category.toLowerCase() == category.toLowerCase())
              .toList();
        }
        if (keyword != null && keyword.trim().isNotEmpty) {
          final q = keyword.trim().toLowerCase();
          items = items
              .where((t) =>
                  t.title.toLowerCase().contains(q) ||
                  t.category.toLowerCase().contains(q))
              .toList();
        }
        return IndicatorsResult(data: items, fromCache: true);
      }
      rethrow;
    }
  }

  @override
  Future<IndicatorsResult<StatTableDetail>> getTableDetail(String id) async {
    final cacheKey = 'table_detail_$id';
    try {
      final data = await remoteDataSource.fetchTableDetail(id);
      await cacheService.saveJson(cacheKey, data.toJson());
      return IndicatorsResult(data: data);
    } catch (_) {
      final cached = cacheService.readJson(cacheKey);
      if (cached != null && cached.data is Map<String, dynamic>) {
        return IndicatorsResult(
          data: StatTableDetail.fromJson(cached.data as Map<String, dynamic>),
          fromCache: true,
        );
      }
      rethrow;
    }
  }

  @override
  bool isBookmarked(String tableId) => cacheService.isSavedBookmark(tableId);

  @override
  Set<String> getBookmarkedIds() => cacheService.getBookmarks();

  @override
  Future<bool> toggleBookmark(String tableId) =>
      cacheService.toggleBookmark(tableId);
}
