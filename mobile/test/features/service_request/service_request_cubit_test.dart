import 'package:bloc_test/bloc_test.dart';
import 'package:bps_banyuasin_mobile/core/network/api_exception.dart';
import 'package:bps_banyuasin_mobile/core/storage/local_cache_service.dart';
import 'package:bps_banyuasin_mobile/features/service_request/domain/entities/service_request_entity.dart';
import 'package:bps_banyuasin_mobile/features/service_request/domain/repositories/service_request_repository.dart';
import 'package:bps_banyuasin_mobile/features/service_request/presentation/cubit/service_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockServiceRequestRepository extends Mock
    implements ServiceRequestRepository {}

void main() {
  late MockServiceRequestRepository repository;

  const sampleInput = ServiceRequestInput(
    type: 'permohonan_data',
    fullName: 'Budi Santoso',
    email: 'budi@example.com',
    phone: '081234567890',
    subject: 'Data PDRB 2025',
    description: 'Kebutuhan penelitian skripsi',
  );

  const sampleRecord = ServiceRequestRecord(
    ticketCode: 'BPS-1607-20261222-A1B2C3D4E5',
    type: 'permohonan_data',
    status: 'pending',
  );

  setUp(() {
    repository = MockServiceRequestRepository();
  });

  blocTest<ServiceRequestCubit, ServiceRequestState>(
    'emits submitting then submitted when request succeeds',
    build: () {
      when(() => repository.submitRequest(sampleInput))
          .thenAnswer((_) async => sampleRecord);
      return ServiceRequestCubit(repository);
    },
    act: (cubit) => cubit.submit(sampleInput),
    expect: () => [
      const ServiceRequestState(
        submitStatus: ServiceRequestStatus.submitting,
      ),
      const ServiceRequestState(
        submitStatus: ServiceRequestStatus.submitted,
        submittedRecord: sampleRecord,
      ),
    ],
  );

  blocTest<ServiceRequestCubit, ServiceRequestState>(
    'emits loading then found when looking up a ticket',
    build: () {
      when(() => repository.lookupByTicket('BPS-1607-20261222-A1B2C3D4E5'))
          .thenAnswer((_) async => sampleRecord);
      return ServiceRequestCubit(repository);
    },
    act: (cubit) => cubit.lookupTicket('BPS-1607-20261222-A1B2C3D4E5'),
    expect: () => [
      const ServiceRequestState(lookupStatus: TicketLookupStatus.loading),
      const ServiceRequestState(
        lookupStatus: TicketLookupStatus.found,
        lookedUpRecord: sampleRecord,
      ),
    ],
  );

  blocTest<ServiceRequestCubit, ServiceRequestState>(
    'emits failure with rate limit message when lookup returns 429',
    build: () {
      when(() => repository.lookupByTicket('BPS-1607-20261222-A1B2C3D4E5'))
          .thenThrow(const ApiException(
        statusCode: 429,
        message: 'Terlalu banyak percobaan pengecekan tiket.',
      ));
      return ServiceRequestCubit(repository);
    },
    act: (cubit) => cubit.lookupTicket('BPS-1607-20261222-A1B2C3D4E5'),
    expect: () => [
      const ServiceRequestState(lookupStatus: TicketLookupStatus.loading),
      const ServiceRequestState(
        lookupStatus: TicketLookupStatus.failure,
        lookupError: 'Terlalu banyak percobaan pengecekan tiket.',
      ),
    ],
  );

  test('submit persists ticket code into recentTickets cache', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cache = LocalCacheService(prefs);
    when(() => repository.submitRequest(sampleInput))
        .thenAnswer((_) async => sampleRecord);

    final cubit = ServiceRequestCubit(repository, cacheService: cache);
    await cubit.submit(sampleInput);

    expect(cubit.state.recentTickets, ['BPS-1607-20261222-A1B2C3D4E5']);
    expect(cache.getRecentTickets(), ['BPS-1607-20261222-A1B2C3D4E5']);
    await cubit.close();
  });
}
