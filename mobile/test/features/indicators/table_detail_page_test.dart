import 'package:bps_banyuasin_mobile/core/theme/app_theme.dart';
import 'package:bps_banyuasin_mobile/features/indicators/domain/entities/indicator_entities.dart';
import 'package:bps_banyuasin_mobile/features/indicators/domain/repositories/indicators_repository.dart';
import 'package:bps_banyuasin_mobile/features/indicators/presentation/cubit/table_detail_cubit.dart';
import 'package:bps_banyuasin_mobile/features/indicators/presentation/pages/table_detail_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockIndicatorsRepository extends Mock implements IndicatorsRepository {}

void main() {
  late MockIndicatorsRepository repository;
  late TableDetailCubit cubit;

  const sampleTable = StatTableDetail(
    id: 'ipm-banyuasin',
    title: 'Indeks Pembangunan Manusia (IPM) Kabupaten Banyuasin (2021–2025)',
    category: 'Sosial',
    unit: 'Poin',
    period: '2021–2025',
    updatedAt: '2026-05-20',
    source: 'BPS Kabupaten Banyuasin',
    columns: ['Komponen', '2024', '2025'],
    rows: [
      ['IPM Banyuasin', '70,84', '71,48'],
    ],
    chart: TableChartData(
      type: 'line',
      xLabel: 'Tahun',
      yLabel: 'Nilai IPM (Poin)',
      points: [
        ChartPoint(label: '2024', value: 70.84),
        ChartPoint(label: '2025', value: 71.48),
      ],
    ),
    interpretation: TableInterpretation(
      definition: 'IPM mengukur capaian kualitas pembangunan manusia.',
      howToRead: 'Semakin tinggi nilai IPM (0–100), semakin baik.',
      exampleReading: 'IPM Banyuasin 2025 sebesar 71,48 poin (kategori Tinggi).',
      keyInsights: [
        'Menembus kategori Tinggi sejak 2023.',
        'Seluruh komponen pembentuk naik konsisten.',
        'Pengeluaran per kapita meningkat.',
      ],
      methodologyNote: 'Klasifikasi BPS: Tinggi berada pada rentang 70–79,99.',
    ),
  );

  setUp(() async {
    repository = MockIndicatorsRepository();
    when(() => repository.getTableDetail('ipm-banyuasin')).thenAnswer(
      (_) async => const IndicatorsResult(data: sampleTable),
    );
    when(() => repository.isBookmarked('ipm-banyuasin')).thenReturn(false);

    cubit = TableDetailCubit(repository);
    await cubit.loadTable('ipm-banyuasin');
  });

  tearDown(() async {
    await cubit.close();
  });

  testWidgets(
      'renders Tabel and Grafik & Interpretasi segments with guide below chart',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider.value(
          value: cubit,
          child: const TableDetailPage(tableId: 'ipm-banyuasin'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.copy_all_rounded), findsOneWidget);
    expect(find.byTooltip('Salin Data'), findsOneWidget);
    expect(find.byTooltip('Simpan'), findsOneWidget);
    expect(find.text('Tabel'), findsOneWidget);
    expect(find.text('Grafik & Interpretasi'), findsOneWidget);
    expect(find.text('Cara Baca'), findsNothing);
    expect(
      find.text('Bingung arti angkanya? Lihat Grafik & Interpretasi'),
      findsOneWidget,
    );

    await tester.tap(find.text('Grafik & Interpretasi'));
    await tester.pumpAndSettle();

    expect(find.text('Nilai IPM (Poin)'), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Panduan Interpretasi Data'),
      200,
      scrollable: scrollable,
    );
    expect(
      find.text('Panduan Interpretasi Data'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('IPM mengukur capaian kualitas pembangunan manusia.'),
      200,
      scrollable: scrollable,
    );
    expect(
      find.text('IPM mengukur capaian kualitas pembangunan manusia.'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('IPM Banyuasin 2025 sebesar 71,48 poin (kategori Tinggi).'),
      200,
      scrollable: scrollable,
    );
    expect(
      find.text('IPM Banyuasin 2025 sebesar 71,48 poin (kategori Tinggi).'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Menembus kategori Tinggi sejak 2023.'),
      200,
      scrollable: scrollable,
    );
    expect(
      find.text('Menembus kategori Tinggi sejak 2023.'),
      findsOneWidget,
    );
  });

  testWidgets(
      'renders TableDetailPage cleanly on small screen (360x640) with large font (1.5x) without overflow',
      (tester) async {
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
        child: MaterialApp(
          theme: AppTheme.dark,
          home: BlocProvider.value(
            value: cubit,
            child: const TableDetailPage(tableId: 'ipm-banyuasin'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Buka bottom sheet salin data & tutup kembali
    await tester.tap(find.byTooltip('Salin Data'));
    await tester.pumpAndSettle();
    expect(find.text('Salin Tabel (Format CSV)'), findsOneWidget);
    expect(find.text('Salin Ringkasan Data'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final sheetScrollable = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Tutup'),
      200,
      scrollable: sheetScrollable.first,
    );
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Pindah ke tab Grafik & Interpretasi lalu gulir sampai footer
    final listScrollable = find.byType(ListView);
    await tester.scrollUntilVisible(
      find.text('Grafik & Interpretasi'),
      150,
      scrollable: find.descendant(
        of: listScrollable,
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.ensureVisible(find.text('Grafik & Interpretasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grafik & Interpretasi'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Catatan Konsep & Metodologi BPS'),
      250,
      scrollable: find.descendant(
        of: listScrollable,
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('Catatan Konsep & Metodologi BPS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('toCsvString and toSummaryText format table content cleanly', () {
    final csv = sampleTable.toCsvString();
    expect(csv, contains('Komponen,2024,2025'));
    expect(csv, contains('IPM Banyuasin,"70,84","71,48"'));

    final summary = sampleTable.toSummaryText();
    expect(summary, contains('Indeks Pembangunan Manusia'));
    expect(summary, contains('Kategori: Sosial'));
    expect(summary, contains('Contoh Interpretasi:'));
    expect(summary, contains('Sumber: BPS Kabupaten Banyuasin'));
  });
}
