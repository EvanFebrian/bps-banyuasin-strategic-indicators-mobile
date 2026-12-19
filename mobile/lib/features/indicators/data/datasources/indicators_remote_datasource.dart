import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/indicator_entities.dart';

class IndicatorsRemoteDataSource {
  const IndicatorsRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<List<StrategicIndicator>> fetchIndicators() async {
    final json = await _apiClient.get('/indicators');
    final raw = json['data'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(StrategicIndicator.fromJson)
        .toList();
  }

  Future<List<StatTableSummary>> fetchTables({
    String? category,
    String? keyword,
  }) async {
    final params = <String, dynamic>{};
    if (category != null && category.isNotEmpty && category != 'Semua') {
      params['category'] = category;
    }
    if (keyword != null && keyword.trim().isNotEmpty) {
      params['keyword'] = keyword.trim();
    }
    final json = await _apiClient.get('/tables', queryParameters: params);
    final raw = json['data'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(StatTableSummary.fromJson)
        .toList();
  }

  Future<StatTableDetail> fetchTableDetail(String id) async {
    final json = await _apiClient.get('/tables/$id');
    final raw = json['data'];
    if (raw is! Map<String, dynamic>) {
      throw const ApiException(message: 'Format detail tabel tidak valid.');
    }
    return StatTableDetail.fromJson(raw);
  }
}
