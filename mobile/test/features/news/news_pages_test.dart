import 'package:bps_banyuasin_mobile/core/theme/app_theme.dart';
import 'package:bps_banyuasin_mobile/features/news/domain/entities/news_item.dart';
import 'package:bps_banyuasin_mobile/features/news/domain/repositories/news_repository.dart';
import 'package:bps_banyuasin_mobile/features/news/presentation/cubit/news_cubit.dart';
import 'package:bps_banyuasin_mobile/features/news/presentation/pages/news_detail_page.dart';
import 'package:bps_banyuasin_mobile/features/news/presentation/pages/news_list_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockNewsRepository extends Mock implements NewsRepository {}

void main() {
  late MockNewsRepository repository;

  const sampleItems = [
    NewsItem(
      id: 'brs-1',
      title: 'Perkembangan Indeks Pembangunan Manusia Kabupaten Banyuasin',
      category: 'Berita Resmi Statistik',
      releaseDate: '2026-05-15',
      summary: 'IPM Banyuasin terus menunjukkan peningkatan yang konsisten.',
      content:
          'Badan Pusat Statistik Kabupaten Banyuasin mencatat peningkatan IPM secara berkelanjutan pada periode terbaru.',
      sourceUrl: 'https://banyuasinkab.bps.go.id/',
    ),
    NewsItem(
      id: 'keg-1',
      title: 'Pembinaan Statistik Sektoral Bersama Perangkat Daerah',
      category: 'Kegiatan',
      releaseDate: '2026-05-10',
      summary: 'BPS memperkuat kualitas data pembangunan bersama dinas terkait.',
      content:
          'Kegiatan pembinaan ini bertujuan meningkatkan literasi dan kualitas data statistik di lingkungan daerah.',
      sourceUrl: 'https://banyuasinkab.bps.go.id/',
    ),
  ];

  setUp(() {
    repository = MockNewsRepository();
    when(() => repository.getNews(
          keyword: any(named: 'keyword'),
          category: any(named: 'category'),
        )).thenAnswer(
      (_) async => const NewsResult(data: sampleItems),
    );
    when(() => repository.getNewsDetail('brs-1')).thenAnswer(
      (_) async => NewsResult(data: sampleItems.first),
    );
  });

  testWidgets(
      'renders NewsListPage cleanly on small screen (360x640) with large font (1.5x) without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = NewsCubit(repository);
    await cubit.loadNews();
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
            child: const NewsListPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Berita Statistik'), findsOneWidget);
    expect(find.byTooltip('Muat Ulang'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final listScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );

    await tester.scrollUntilVisible(
      find.text('Kegiatan').first,
      150,
      scrollable: listScrollable.first,
    );
    await tester.ensureVisible(find.text('Kegiatan').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kegiatan').first);
    await tester.pumpAndSettle();
    verify(() => repository.getNews(keyword: '', category: 'Kegiatan'))
        .called(1);

    await tester.scrollUntilVisible(
      find.text('Baca Selengkapnya').first,
      200,
      scrollable: listScrollable.first,
    );
    expect(find.text('Baca Selengkapnya'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'renders NewsDetailPage cleanly on small screen (360x640) with large font (1.5x) in Dark Mode without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = NewsDetailCubit(repository);
    await cubit.loadDetail('brs-1');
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
            child: const NewsDetailPage(newsId: 'brs-1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Kembali'), findsOneWidget);
    expect(find.text('Baca Berita'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Buka di Website Resmi BPS'));
    await tester.pumpAndSettle();
    expect(find.text('Buka di Website Resmi BPS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
