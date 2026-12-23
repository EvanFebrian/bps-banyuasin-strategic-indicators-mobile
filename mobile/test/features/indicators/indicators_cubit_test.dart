import 'package:bloc_test/bloc_test.dart';
import 'package:bps_banyuasin_mobile/core/network/api_exception.dart';
import 'package:bps_banyuasin_mobile/features/indicators/domain/entities/indicator_entities.dart';
import 'package:bps_banyuasin_mobile/features/indicators/domain/repositories/indicators_repository.dart';
import 'package:bps_banyuasin_mobile/features/indicators/presentation/cubit/indicators_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockIndicatorsRepository extends Mock implements IndicatorsRepository {}

void main() {
  late MockIndicatorsRepository repository;

  const sampleIndicators = [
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
  ];

  const sampleTables = [
    StatTableSummary(
      id: 'penduduk-kecamatan',
      title: 'Jumlah Penduduk Menurut Kecamatan',
      category: 'Kependudukan',
      unit: 'Jiwa',
      period: '2023-2025',
      updatedAt: '2026-06-15',
      source: 'BPS Kabupaten Banyuasin',
    ),
  ];

  setUp(() {
    repository = MockIndicatorsRepository();
    when(() => repository.getBookmarkedIds()).thenReturn(const <String>{});
  });

  blocTest<IndicatorsCubit, IndicatorsState>(
    'emits loading then success when loadAll succeeds',
    build: () {
      when(() => repository.getIndicators()).thenAnswer(
        (_) async => const IndicatorsResult(data: sampleIndicators),
      );
      when(() => repository.getTables(
            category: any(named: 'category'),
            keyword: any(named: 'keyword'),
          )).thenAnswer(
        (_) async => const IndicatorsResult(data: sampleTables),
      );
      return IndicatorsCubit(repository);
    },
    act: (cubit) => cubit.loadAll(),
    expect: () => [
      const IndicatorsState(status: IndicatorsStatus.loading),
      const IndicatorsState(
        status: IndicatorsStatus.success,
        indicators: sampleIndicators,
        tables: sampleTables,
      ),
    ],
  );

  blocTest<IndicatorsCubit, IndicatorsState>(
    'emits failure when ApiException is thrown',
    build: () {
      when(() => repository.getIndicators()).thenThrow(
        const ApiException(message: 'Server tidak merespons.'),
      );
      return IndicatorsCubit(repository);
    },
    act: (cubit) => cubit.loadAll(),
    expect: () => [
      const IndicatorsState(status: IndicatorsStatus.loading),
      const IndicatorsState(
        status: IndicatorsStatus.failure,
        errorMessage: 'Server tidak merespons.',
      ),
    ],
  );

  blocTest<IndicatorsCubit, IndicatorsState>(
    'selectCategory Tersimpan filters tables to bookmarked ids',
    build: () {
      const otherTable = StatTableSummary(
        id: 'ipm-banyuasin',
        title: 'IPM Kabupaten Banyuasin',
        category: 'Sosial',
        unit: 'Poin',
        period: '2021-2025',
        updatedAt: '2026-05-20',
        source: 'BPS Kabupaten Banyuasin',
      );
      when(() => repository.getBookmarkedIds())
          .thenReturn(const {'penduduk-kecamatan'});
      when(() => repository.getTables(
            category: 'Semua',
            keyword: '',
          )).thenAnswer(
        (_) async => IndicatorsResult(
          data: [sampleTables[0], otherTable],
        ),
      );
      return IndicatorsCubit(repository);
    },
    act: (cubit) => cubit.selectCategory('Tersimpan'),
    expect: () => [
      const IndicatorsState(selectedCategory: 'Tersimpan'),
      const IndicatorsState(
        status: IndicatorsStatus.success,
        selectedCategory: 'Tersimpan',
        tables: sampleTables,
        bookmarkedIds: {'penduduk-kecamatan'},
      ),
    ],
  );
}
