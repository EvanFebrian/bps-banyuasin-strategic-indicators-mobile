import 'package:bps_banyuasin_mobile/core/di/injection.dart';
import 'package:bps_banyuasin_mobile/core/theme/display_preference_cubit.dart';
import 'package:bps_banyuasin_mobile/core/theme/theme_cubit.dart';
import 'package:bps_banyuasin_mobile/features/indicators/domain/entities/indicator_entities.dart';
import 'package:bps_banyuasin_mobile/features/indicators/domain/repositories/indicators_repository.dart';
import 'package:bps_banyuasin_mobile/features/indicators/presentation/cubit/indicators_cubit.dart';
import 'package:bps_banyuasin_mobile/features/indicators/presentation/cubit/table_detail_cubit.dart';
import 'package:bps_banyuasin_mobile/features/news/domain/repositories/news_repository.dart';
import 'package:bps_banyuasin_mobile/features/news/presentation/cubit/news_cubit.dart';
import 'package:bps_banyuasin_mobile/features/publications/domain/repositories/publications_repository.dart';
import 'package:bps_banyuasin_mobile/features/publications/presentation/cubit/publications_cubit.dart';
import 'package:bps_banyuasin_mobile/features/service_request/domain/repositories/service_request_repository.dart';
import 'package:bps_banyuasin_mobile/features/service_request/presentation/cubit/service_request_cubit.dart';
import 'package:bps_banyuasin_mobile/features/survey/domain/entities/survey_entity.dart';
import 'package:bps_banyuasin_mobile/features/survey/domain/repositories/survey_repository.dart';
import 'package:bps_banyuasin_mobile/features/survey/presentation/cubit/survey_cubit.dart';
import 'package:bps_banyuasin_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockIndicatorsRepository extends Mock implements IndicatorsRepository {}

class MockNewsRepository extends Mock implements NewsRepository {}

class MockPublicationsRepository extends Mock
    implements PublicationsRepository {}

class MockServiceRequestRepository extends Mock
    implements ServiceRequestRepository {}

class MockSurveyRepository extends Mock implements SurveyRepository {}

void main() {
  setUp(() async {
    await sl.reset();

    final indicatorsRepo = MockIndicatorsRepository();
    when(() => indicatorsRepo.getIndicators()).thenAnswer(
      (_) async => const IndicatorsResult(
        data: [
          StrategicIndicator(
            id: 'pop',
            title: 'Jumlah Penduduk',
            value: '857.420',
            unit: 'Jiwa',
            period: '2025',
            change: '+1,12%',
            trend: 'up',
            category: 'Kependudukan',
            tableId: 'penduduk-kecamatan',
          ),
        ],
      ),
    );
    when(() => indicatorsRepo.getTables(
          category: any(named: 'category'),
          keyword: any(named: 'keyword'),
        )).thenAnswer(
      (_) async => const IndicatorsResult(
        data: [
          StatTableSummary(
            id: 'penduduk-kecamatan',
            title: 'Jumlah Penduduk Menurut Kecamatan di Kabupaten Banyuasin',
            category: 'Kependudukan',
            unit: 'Jiwa',
            period: '2025',
            updatedAt: '2026-05-01',
            source: 'BPS Kabupaten Banyuasin',
          ),
        ],
      ),
    );
    when(() => indicatorsRepo.getBookmarkedIds()).thenReturn(const <String>{});

    final newsRepo = MockNewsRepository();
    when(() => newsRepo.getNews(
          keyword: any(named: 'keyword'),
          category: any(named: 'category'),
        )).thenAnswer(
      (_) async => const NewsResult(data: []),
    );

    final pubsRepo = MockPublicationsRepository();
    when(() => pubsRepo.getPublications(keyword: any(named: 'keyword')))
        .thenAnswer((_) async => const PublicationsResult(data: []));

    final reqRepo = MockServiceRequestRepository();

    final surveyRepo = MockSurveyRepository();
    when(() => surveyRepo.getSummary()).thenAnswer(
      (_) async => const SurveySummary(
        totalResponses: 0,
        avgOverall: 0,
        avgDataQuality: 0,
        avgServiceSpeed: 0,
        avgEaseOfAccess: 0,
      ),
    );

    sl.registerFactory<IndicatorsCubit>(() => IndicatorsCubit(indicatorsRepo));
    sl.registerFactory<TableDetailCubit>(
      () => TableDetailCubit(indicatorsRepo),
    );
    sl.registerFactory<NewsCubit>(() => NewsCubit(newsRepo));
    sl.registerFactory<NewsDetailCubit>(() => NewsDetailCubit(newsRepo));
    sl.registerFactory<PublicationsCubit>(() => PublicationsCubit(pubsRepo));
    sl.registerFactory<PublicationDetailCubit>(
      () => PublicationDetailCubit(pubsRepo),
    );
    sl.registerFactory<ServiceRequestCubit>(
      () => ServiceRequestCubit(reqRepo),
    );
    sl.registerFactory<SurveyCubit>(() => SurveyCubit(surveyRepo));
    sl.registerLazySingleton<ThemeCubit>(ThemeCubit.new);
    sl.registerLazySingleton<DisplayPreferenceCubit>(
      DisplayPreferenceCubit.new,
    );
  });

  tearDown(() async {
    if (sl.isRegistered<ThemeCubit>()) {
      await sl<ThemeCubit>().close();
    }
    if (sl.isRegistered<DisplayPreferenceCubit>()) {
      await sl<DisplayPreferenceCubit>().close();
    }
    await sl.reset();
  });

  testWidgets('renders all 5 bottom navigation destinations and Home labels',
      (tester) async {
    await tester.pumpWidget(const SiBanyuasinApp());
    await tester.pumpAndSettle();

    expect(find.byTooltip('Tampilan'), findsOneWidget);
    expect(find.byTooltip('Info'), findsOneWidget);
    expect(find.byTooltip('Muat Ulang'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Berita'), findsWidgets);
    expect(find.text('Publikasi'), findsWidgets);
    expect(find.text('Layanan'), findsWidgets);
    expect(find.text('Survei'), findsOneWidget);
    expect(find.text('Tabel'), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Jumlah Penduduk').first,
      200,
      scrollable: scrollable,
    );
    expect(find.text('Jumlah Penduduk'), findsWidgets);
    expect(find.textContaining('Naik'), findsWidgets);
  });

  testWidgets(
      'renders Home cleanly on small screen (360x640) with large font (1.5x) without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.5),
          disableAnimations: true,
        ),
        child: SiBanyuasinApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('SiBanyuasin'), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Jumlah Penduduk').first,
      200,
      scrollable: scrollable,
    );
    expect(find.text('Jumlah Penduduk'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Daftar Tabel Data'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('Daftar Tabel Data'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Open appearance sheet from pinned header
    await tester.tap(find.byTooltip('Tampilan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan Tampilan'), findsOneWidget);
    expect(find.text('Tampilan Solid (Hemat Performa)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final sheetScrollable = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Tampilan Solid (Hemat Performa)'),
      200,
      scrollable: sheetScrollable.first,
    );
    await tester.tap(find.text('Tampilan Solid (Hemat Performa)'));
    await tester.pumpAndSettle();
    expect(sl<DisplayPreferenceCubit>().state, isTrue);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Selesai'),
      200,
      scrollable: sheetScrollable.first,
    );
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
