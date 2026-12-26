import '../entities/news_item.dart';

class NewsResult<T> {
  const NewsResult({required this.data, this.fromCache = false});

  final T data;
  final bool fromCache;
}

abstract class NewsRepository {
  Future<NewsResult<List<NewsItem>>> getNews({
    String? keyword,
    String? category,
  });
  Future<NewsResult<NewsItem>> getNewsDetail(String id);
}
