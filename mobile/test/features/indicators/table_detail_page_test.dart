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
        home: BlocProvider.value(
          value: cubit,
          child: const TableDetailPage(tableId: 'ipm-banyuasin'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.copy_all_rounded), findsOneWidget);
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
