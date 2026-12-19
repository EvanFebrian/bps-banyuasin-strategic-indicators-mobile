import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/publication_item.dart';

class PublicationsRemoteDataSource {
  const PublicationsRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<List<PublicationItem>> fetchPublications({String? keyword}) async {
    final params = <String, dynamic>{};
    if (keyword != null && keyword.trim().isNotEmpty) {
      params['keyword'] = keyword.trim();
    }
    final json = await _apiClient.get('/publications', queryParameters: params);
    final raw = json['data'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(PublicationItem.fromJson)
        .toList();
  }

  Future<PublicationItem> fetchPublicationDetail(String id) async {
    final json = await _apiClient.get('/publications/$id');
    final raw = json['data'];
    if (raw is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Format detail publikasi tidak valid.',
      );
    }
    return PublicationItem.fromJson(raw);
  }
}
