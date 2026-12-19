import 'package:equatable/equatable.dart';

class NewsItem extends Equatable {
  const NewsItem({
    required this.id,
    required this.title,
    required this.category,
    required this.releaseDate,
    required this.summary,
    required this.content,
    required this.sourceUrl,
  });

  final String id;
  final String title;
  final String category;
  final String releaseDate;
  final String summary;
  final String content;
  final String sourceUrl;

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Berita',
      releaseDate: json['release_date']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      sourceUrl: json['source_url']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'release_date': releaseDate,
        'summary': summary,
        'content': content,
        'source_url': sourceUrl,
      };

  @override
  List<Object?> get props => [
        id,
        title,
        category,
        releaseDate,
        summary,
        content,
        sourceUrl,
      ];
}
