import 'package:bps_banyuasin_mobile/core/theme/app_theme.dart';
import 'package:bps_banyuasin_mobile/features/publications/domain/entities/publication_item.dart';
import 'package:bps_banyuasin_mobile/features/publications/domain/repositories/publications_repository.dart';
import 'package:bps_banyuasin_mobile/features/publications/presentation/cubit/publications_cubit.dart';
import 'package:bps_banyuasin_mobile/features/publications/presentation/pages/publication_detail_page.dart';
import 'package:bps_banyuasin_mobile/features/publications/presentation/pages/publications_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockPublicationsRepository extends Mock
    implements PublicationsRepository {}

void main() {
  late MockPublicationsRepository repository;

  const samplePubs = [
    PublicationItem(
      id: 'pub-2026',
      title: 'Kabupaten Banyuasin Dalam Angka 2026',
      catalogNo: '1102001.1607',
      publicationNo: '16070.2601',
      issn: '0215-6105',
      releaseDate: '2026-02-28',
      fileSize: '8,4 MB',
      abstractText:
          'Publikasi tahunan yang memuat data kependudukan, sosial, dan ekonomi Kabupaten Banyuasin.',
      coverUrl: '',
      pdfUrl: 'https://banyuasinkab.bps.go.id/',
    ),
    PublicationItem(
      id: 'pub-2025',
      title: 'PDRB Kabupaten Banyuasin 2025',
      catalogNo: '9302001.1607',
      publicationNo: '16070.2504',
      issn: '2598-1234',
      releaseDate: '2025-04-10',
      fileSize: '4,2 MB',
      abstractText: 'Ringkasan perkembangan ekonomi regional Kabupaten Banyuasin.',
      coverUrl: '',
      pdfUrl: 'https://banyuasinkab.bps.go.id/',
    ),
  ];

  setUp(() {
    repository = MockPublicationsRepository();
    when(() => repository.getPublications(keyword: any(named: 'keyword')))
        .thenAnswer(
      (_) async => const PublicationsResult(data: samplePubs),
    );
    when(() => repository.getPublicationDetail('pub-2026')).thenAnswer(
      (_) async => PublicationsResult(data: samplePubs.first),
    );
  });

  testWidgets(
      'renders PublicationsPage cleanly on small screen (360x640) with large font (1.5x) without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = PublicationsCubit(repository);
    await cubit.loadPublications();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.5),
          disableAnimations: true,
        ),
        child: MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider.value(
            value: cubit,
            child: const PublicationsPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Publikasi Statistik'), findsOneWidget);
    expect(find.byTooltip('Muat Ulang'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final listScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );

    await tester.scrollUntilVisible(
      find.text('2025'),
      150,
      scrollable: listScrollable.first,
    );
    await tester.ensureVisible(find.text('2025'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2025'));
    await tester.pumpAndSettle();
    expect(find.text('PDRB Kabupaten Banyuasin 2025'), findsOneWidget);
    expect(find.text('Kabupaten Banyuasin Dalam Angka 2026'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Lihat Detail & Unduh'),
      200,
      scrollable: listScrollable.first,
    );
    expect(find.text('Lihat Detail & Unduh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'renders PublicationDetailPage cleanly on small screen (360x640) with large font (1.5x) in Dark Mode without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = PublicationDetailCubit(repository);
    await cubit.loadDetail('pub-2026');
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.5),
          disableAnimations: true,
        ),
        child: MaterialApp(
          theme: AppTheme.dark,
          home: BlocProvider.value(
            value: cubit,
            child: const PublicationDetailPage(publicationId: 'pub-2026'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Kembali'), findsOneWidget);
    expect(find.text('Detail Publikasi'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Buka / Unduh Publikasi (PDF)'));
    await tester.pumpAndSettle();
    expect(find.text('Buka / Unduh Publikasi (PDF)'), findsOneWidget);

    await tester.ensureVisible(find.text('Salin Kutipan'));
    await tester.pumpAndSettle();
    expect(find.text('Salin Kutipan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
