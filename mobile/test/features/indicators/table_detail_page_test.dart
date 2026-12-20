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

  testWidgets('renders Tabel, Grafik, Cara Baca segments and opens guide view',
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

    expect(find.text('Tabel'), findsOneWidget);
    expect(find.text('Grafik'), findsOneWidget);
    expect(find.text('Cara Baca'), findsOneWidget);
    expect(
      find.text('Bingung arti angkanya? Lihat panduan Cara Baca'),
      findsOneWidget,
    );

    await tester.tap(find.text('Cara Baca'));
    await tester.pumpAndSettle();

    expect(
      find.text('IPM mengukur capaian kualitas pembangunan manusia.'),
      findsOneWidget,
    );
    expect(
      find.text('IPM Banyuasin 2025 sebesar 71,48 poin (kategori Tinggi).'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Menembus kategori Tinggi sejak 2023.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Menembus kategori Tinggi sejak 2023.'),
      findsOneWidget,
    );
  });
}
