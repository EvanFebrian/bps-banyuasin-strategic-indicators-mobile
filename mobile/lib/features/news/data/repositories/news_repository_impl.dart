import '../../../../core/storage/local_cache_service.dart';
import '../../domain/entities/news_item.dart';
import '../../domain/repositories/news_repository.dart';
import '../datasources/news_remote_datasource.dart';

class NewsRepositoryImpl implements NewsRepository {
  const NewsRepositoryImpl({
    required this.remoteDataSource,
    required this.cacheService,
  });

  final NewsRemoteDataSource remoteDataSource;
  final LocalCacheService cacheService;

  static const String _cacheKey = 'bps_news_list';

  @override
  Future<NewsResult<List<NewsItem>>> getNews({
    String? keyword,
    String? category,
  }) async {
    final hasKeyword = keyword != null && keyword.trim().isNotEmpty;
    final hasCategory =
        category != null && category.isNotEmpty && category != 'Semua';
    final isUnfiltered = !hasKeyword && !hasCategory;
    try {
      final items = await remoteDataSource.fetchNews(
        keyword: keyword,
        category: category,
      );
      if (isUnfiltered) {
        await cacheService.saveJson(
          _cacheKey,
          items.map((e) => e.toJson()).toList(),
        );
      }
      return NewsResult(data: items);
    } catch (_) {
      final cached = cacheService.readJson(_cacheKey);
      if (cached != null && cached.data is List<dynamic>) {
        var items = (cached.data as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .map(NewsItem.fromJson)
            .toList();
        if (hasCategory) {
          items = items
              .where((n) => n.category.toLowerCase() == category.toLowerCase())
              .toList();
        }
        if (hasKeyword) {
          final q = keyword.trim().toLowerCase();
          items = items
              .where((n) =>
                  n.title.toLowerCase().contains(q) ||
                  n.summary.toLowerCase().contains(q))
              .toList();
        }
        return NewsResult(data: items, fromCache: true);
      }
      rethrow;
    }
  }

  @override
  Future<NewsResult<NewsItem>> getNewsDetail(String id) async {
    final cacheKey = 'news_detail_$id';
    try {
      final item = await remoteDataSource.fetchNewsDetail(id);
      await cacheService.saveJson(cacheKey, item.toJson());
      return NewsResult(data: item);
    } catch (_) {
      final cached = cacheService.readJson(cacheKey);
      if (cached != null && cached.data is Map<String, dynamic>) {
        return NewsResult(
          data: NewsItem.fromJson(cached.data as Map<String, dynamic>),
          fromCache: true,
        );
      }
      rethrow;
    }
  }
}
