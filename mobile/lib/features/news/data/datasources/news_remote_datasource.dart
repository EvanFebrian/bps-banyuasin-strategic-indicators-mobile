import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/news_item.dart';

class NewsRemoteDataSource {
  const NewsRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<List<NewsItem>> fetchNews({
    String? keyword,
    String? category,
  }) async {
    final params = <String, dynamic>{};
    if (keyword != null && keyword.trim().isNotEmpty) {
      params['keyword'] = keyword.trim();
    }
    if (category != null && category.isNotEmpty && category != 'Semua') {
      params['category'] = category;
    }
    final json = await _apiClient.get('/news', queryParameters: params);
    final raw = json['data'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(NewsItem.fromJson)
        .toList();
  }

  Future<NewsItem> fetchNewsDetail(String id) async {
    final json = await _apiClient.get('/news/$id');
    final raw = json['data'];
    if (raw is! Map<String, dynamic>) {
      throw const ApiException(message: 'Format detail berita tidak valid.');
    }
    return NewsItem.fromJson(raw);
  }
}
