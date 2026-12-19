import '../../../../core/storage/local_cache_service.dart';
import '../../domain/entities/publication_item.dart';
import '../../domain/repositories/publications_repository.dart';
import '../datasources/publications_remote_datasource.dart';

class PublicationsRepositoryImpl implements PublicationsRepository {
  const PublicationsRepositoryImpl({
    required this.remoteDataSource,
    required this.cacheService,
  });

  final PublicationsRemoteDataSource remoteDataSource;
  final LocalCacheService cacheService;

  static const String _cacheKey = 'bps_publications_list';

  @override
  Future<PublicationsResult<List<PublicationItem>>> getPublications({
    String? keyword,
  }) async {
    final isUnfiltered = keyword == null || keyword.trim().isEmpty;
    try {
      final items = await remoteDataSource.fetchPublications(keyword: keyword);
      if (isUnfiltered) {
        await cacheService.saveJson(
          _cacheKey,
          items.map((e) => e.toJson()).toList(),
        );
      }
      return PublicationsResult(data: items);
    } catch (_) {
      final cached = cacheService.readJson(_cacheKey);
      if (cached != null && cached.data is List<dynamic>) {
        var items = (cached.data as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .map(PublicationItem.fromJson)
            .toList();
        if (!isUnfiltered) {
          final q = keyword.trim().toLowerCase();
          items = items
              .where((p) =>
                  p.title.toLowerCase().contains(q) ||
                  p.abstractText.toLowerCase().contains(q))
              .toList();
        }
        return PublicationsResult(data: items, fromCache: true);
      }
      rethrow;
    }
  }

  @override
  Future<PublicationsResult<PublicationItem>> getPublicationDetail(
    String id,
  ) async {
    final cacheKey = 'publication_detail_$id';
    try {
      final item = await remoteDataSource.fetchPublicationDetail(id);
      await cacheService.saveJson(cacheKey, item.toJson());
      return PublicationsResult(data: item);
    } catch (_) {
      final cached = cacheService.readJson(cacheKey);
      if (cached != null && cached.data is Map<String, dynamic>) {
        return PublicationsResult(
          data: PublicationItem.fromJson(cached.data as Map<String, dynamic>),
          fromCache: true,
        );
      }
      rethrow;
    }
  }
}
