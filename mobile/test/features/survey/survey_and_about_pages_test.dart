import 'package:bps_banyuasin_mobile/core/theme/app_theme.dart';
import 'package:bps_banyuasin_mobile/core/theme/display_preference_cubit.dart';
import 'package:bps_banyuasin_mobile/core/theme/theme_cubit.dart';
import 'package:bps_banyuasin_mobile/features/about/presentation/pages/about_page.dart';
import 'package:bps_banyuasin_mobile/features/survey/domain/entities/survey_entity.dart';
import 'package:bps_banyuasin_mobile/features/survey/domain/repositories/survey_repository.dart';
import 'package:bps_banyuasin_mobile/features/survey/presentation/cubit/survey_cubit.dart';
import 'package:bps_banyuasin_mobile/features/survey/presentation/pages/survey_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockSurveyRepository extends Mock implements SurveyRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const SurveySubmission(
        serviceUsed: 'Tabel Indikator Strategis',
        ratingOverall: 5,
        ratingDataQuality: 5,
        ratingServiceSpeed: 5,
        ratingEaseOfAccess: 5,
      ),
    );
  });

  testWidgets(
      'SurveyPage requires confirmation dialog before submitting and renders cleanly on 360x640 with 1.5x font',
      (tester) async {
    final repo = MockSurveyRepository();
    when(() => repo.getSummary()).thenAnswer(
      (_) async => const SurveySummary(
        totalResponses: 12,
        avgOverall: 4.8,
        avgDataQuality: 4.9,
        avgServiceSpeed: 4.7,
        avgEaseOfAccess: 4.8,
      ),
    );
    when(() => repo.submitSurvey(any())).thenAnswer((_) async {});

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = SurveyCubit(repo);
    await cubit.loadSummary();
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
            child: const SurveyPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4.80 / 5.00'), findsOneWidget);
    expect(find.text('Total responden: 12 orang'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final listScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Kirim Penilaian'),
      250,
      scrollable: listScrollable.first,
    );
    await tester.ensureVisible(find.text('Kirim Penilaian'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim Penilaian'));
    await tester.pumpAndSettle();

    // Konfirmasi wajib muncul & submit belum dipanggil
    expect(find.text('Kirim Penilaian Survei?'), findsOneWidget);
    verifyNever(() => repo.submitSurvey(any()));

    // Batal dulu
    await tester.ensureVisible(find.text('Periksa Lagi'));
    await tester.tap(find.text('Periksa Lagi'));
    await tester.pumpAndSettle();
    verifyNever(() => repo.submitSurvey(any()));

    // Kirim ulang dan konfirmasi
    await tester.ensureVisible(find.text('Kirim Penilaian'));
    await tester.tap(find.text('Kirim Penilaian'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ya, Kirim Penilaian'));
    await tester.tap(find.text('Ya, Kirim Penilaian'));
    await tester.pumpAndSettle();

    verify(() => repo.submitSurvey(any())).called(1);
    await tester.scrollUntilVisible(
      find.text('Terima Kasih atas Penilaian Anda!'),
      -250,
      scrollable: listScrollable.first,
    );
    expect(find.text('Terima Kasih atas Penilaian Anda!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'AboutPage opens appearance controls and renders cleanly in Dark Mode on 360x640 with 1.5x font',
      (tester) async {
    final themeCubit = ThemeCubit();
    final displayCubit = DisplayPreferenceCubit();
    addTearDown(themeCubit.close);
    addTearDown(displayCubit.close);

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.5),
          disableAnimations: true,
        ),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>.value(value: themeCubit),
            BlocProvider<DisplayPreferenceCubit>.value(value: displayCubit),
          ],
          child: BlocBuilder<DisplayPreferenceCubit, bool>(
            builder: (context, useSolid) {
              return MaterialApp(
                theme: AppTheme.dark,
                home: VisualStyleScope(
                  useSolidSurface: useSolid,
                  child: const AboutPage(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Kembali'), findsOneWidget);
    expect(find.text('Tentang Aplikasi'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final listScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Buka Pengaturan Tampilan'),
      200,
      scrollable: listScrollable.first,
    );
    await tester.ensureVisible(find.text('Buka Pengaturan Tampilan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka Pengaturan Tampilan'));
    await tester.pumpAndSettle();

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
    expect(displayCubit.state, isTrue);

    await tester.scrollUntilVisible(
      find.text('Selesai'),
      200,
      scrollable: sheetScrollable.first,
    );
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Kebijakan Privasi'),
      250,
      scrollable: listScrollable.first,
    );
    expect(find.text('Kebijakan Privasi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
