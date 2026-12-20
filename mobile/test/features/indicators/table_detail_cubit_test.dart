import 'package:bloc_test/bloc_test.dart';
import 'package:bps_banyuasin_mobile/features/indicators/domain/entities/indicator_entities.dart';
import 'package:bps_banyuasin_mobile/features/indicators/domain/repositories/indicators_repository.dart';
import 'package:bps_banyuasin_mobile/features/indicators/presentation/cubit/table_detail_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockIndicatorsRepository extends Mock implements IndicatorsRepository {}

void main() {
  late MockIndicatorsRepository repository;

  const sampleInterpretation = TableInterpretation(
    definition: 'IPM mengukur capaian kualitas pembangunan manusia.',
    howToRead: 'Semakin tinggi nilai IPM (0–100), semakin baik.',
    exampleReading: 'IPM Banyuasin 2025 sebesar 71,48 poin (kategori Tinggi).',
    keyInsights: [
      'Menembus kategori Tinggi sejak 2023.',
      'Seluruh komponen pembentuk naik konsisten.',
      'Pengeluaran per kapita meningkat.',
    ],
    methodologyNote: 'Klasifikasi BPS: Tinggi berada pada rentang 70–79,99.',
  );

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
    interpretation: sampleInterpretation,
  );

  setUp(() {
    repository = MockIndicatorsRepository();
  });

  blocTest<TableDetailCubit, TableDetailState>(
    'loadTable emits loading then success with interpretation data',
    build: () {
      when(() => repository.getTableDetail('ipm-banyuasin')).thenAnswer(
        (_) async => const IndicatorsResult(data: sampleTable),
      );
      when(() => repository.isBookmarked('ipm-banyuasin')).thenReturn(false);
      return TableDetailCubit(repository);
    },
    act: (cubit) => cubit.loadTable('ipm-banyuasin'),
    expect: () => [
      const TableDetailState(status: TableDetailStatus.loading),
      const TableDetailState(
        status: TableDetailStatus.success,
        table: sampleTable,
        isBookmarked: false,
      ),
    ],
  );

  blocTest<TableDetailCubit, TableDetailState>(
    'setViewMode updates viewMode to guide',
    build: () => TableDetailCubit(repository),
    act: (cubit) => cubit.setViewMode(TableViewMode.guide),
    expect: () => [
      const TableDetailState(viewMode: TableViewMode.guide),
    ],
  );

  blocTest<TableDetailCubit, TableDetailState>(
    'toggleBookmark flips isBookmarked when table is loaded',
    build: () {
      when(() => repository.toggleBookmark('ipm-banyuasin'))
          .thenAnswer((_) async => true);
      return TableDetailCubit(repository);
    },
    seed: () => const TableDetailState(
      status: TableDetailStatus.success,
      table: sampleTable,
      isBookmarked: false,
    ),
    act: (cubit) => cubit.toggleBookmark(),
    expect: () => [
      const TableDetailState(
        status: TableDetailStatus.success,
        table: sampleTable,
        isBookmarked: true,
      ),
    ],
  );
}
