import 'package:bps_banyuasin_mobile/core/di/injection.dart';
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
      (_) async => const IndicatorsResult(data: []),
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
  });

  tearDown(() async {
    if (sl.isRegistered<ThemeCubit>()) {
      await sl<ThemeCubit>().close();
    }
    await sl.reset();
  });

  testWidgets('renders all 5 bottom navigation destinations', (tester) async {
    await tester.pumpWidget(const SiBanyuasinApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.brightness_auto_outlined), findsOneWidget);
    expect(find.text('Indikator'), findsOneWidget);
    expect(find.text('Berita'), findsOneWidget);
    expect(find.text('Publikasi'), findsOneWidget);
    expect(find.text('Layanan'), findsOneWidget);
    expect(find.text('Survei'), findsOneWidget);
    expect(find.text('Jumlah Penduduk'), findsOneWidget);
  });
}
