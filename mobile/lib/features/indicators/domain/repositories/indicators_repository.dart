import '../entities/indicator_entities.dart';

class IndicatorsResult<T> {
  const IndicatorsResult({
    required this.data,
    this.fromCache = false,
  });

  final T data;
  final bool fromCache;
}

abstract class IndicatorsRepository {
  Future<IndicatorsResult<List<StrategicIndicator>>> getIndicators();
  Future<IndicatorsResult<List<StatTableSummary>>> getTables({
    String? category,
    String? keyword,
  });
  Future<IndicatorsResult<StatTableDetail>> getTableDetail(String id);
  bool isBookmarked(String tableId);
  Set<String> getBookmarkedIds();
  Future<bool> toggleBookmark(String tableId);
}
