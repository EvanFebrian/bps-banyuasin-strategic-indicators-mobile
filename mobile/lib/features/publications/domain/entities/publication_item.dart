import 'package:equatable/equatable.dart';

class PublicationItem extends Equatable {
  const PublicationItem({
    required this.id,
    required this.title,
    required this.catalogNo,
    required this.publicationNo,
    required this.issn,
    required this.releaseDate,
    required this.fileSize,
    required this.abstractText,
    required this.coverUrl,
    required this.pdfUrl,
  });

  final String id;
  final String title;
  final String catalogNo;
  final String publicationNo;
  final String issn;
  final String releaseDate;
  final String fileSize;
  final String abstractText;
  final String coverUrl;
  final String pdfUrl;

  String get releaseYear =>
      RegExp(r'\b(20\d{2})\b').firstMatch(releaseDate)?.group(1) ?? '';

  String toCitationText() {
    final year = releaseYear.isNotEmpty ? releaseYear : 'n.d.';
    return 'Badan Pusat Statistik Kabupaten Banyuasin. ($year). $title (No. Katalog: $catalogNo). Banyuasin: BPS Kabupaten Banyuasin.';
  }

  factory PublicationItem.fromJson(Map<String, dynamic> json) {
    return PublicationItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      catalogNo: json['catalog_no']?.toString() ?? '-',
      publicationNo: json['publication_no']?.toString() ?? '-',
      issn: json['issn']?.toString() ?? '-',
      releaseDate: json['release_date']?.toString() ?? '',
      fileSize: json['file_size']?.toString() ?? '-',
      abstractText: json['abstract']?.toString() ?? '',
      coverUrl: json['cover_url']?.toString() ?? '',
      pdfUrl: json['pdf_url']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'catalog_no': catalogNo,
        'publication_no': publicationNo,
        'issn': issn,
        'release_date': releaseDate,
        'file_size': fileSize,
        'abstract': abstractText,
        'cover_url': coverUrl,
        'pdf_url': pdfUrl,
      };

  @override
  List<Object?> get props => [
        id,
        title,
        catalogNo,
        publicationNo,
        issn,
        releaseDate,
        fileSize,
        abstractText,
        coverUrl,
        pdfUrl,
      ];
}
