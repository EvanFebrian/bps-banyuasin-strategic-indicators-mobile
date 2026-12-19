import '../entities/publication_item.dart';

class PublicationsResult<T> {
  const PublicationsResult({required this.data, this.fromCache = false});

  final T data;
  final bool fromCache;
}

abstract class PublicationsRepository {
  Future<PublicationsResult<List<PublicationItem>>> getPublications({
    String? keyword,
  });
  Future<PublicationsResult<PublicationItem>> getPublicationDetail(String id);
}
