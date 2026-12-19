import 'package:bloc_test/bloc_test.dart';
import 'package:bps_banyuasin_mobile/features/service_request/domain/entities/service_request_entity.dart';
import 'package:bps_banyuasin_mobile/features/service_request/domain/repositories/service_request_repository.dart';
import 'package:bps_banyuasin_mobile/features/service_request/presentation/cubit/service_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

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
    ticketCode: 'BPS-1607-20261222-ABCD',
    type: 'permohonan_data',
    fullName: 'Budi Santoso',
    email: 'budi@example.com',
    phone: '081234567890',
    subject: 'Data PDRB 2025',
    description: 'Kebutuhan penelitian skripsi',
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
      when(() => repository.lookupByTicket('BPS-1607-20261222-ABCD'))
          .thenAnswer((_) async => sampleRecord);
      return ServiceRequestCubit(repository);
    },
    act: (cubit) => cubit.lookupTicket('BPS-1607-20261222-ABCD'),
    expect: () => [
      const ServiceRequestState(lookupStatus: TicketLookupStatus.loading),
      const ServiceRequestState(
        lookupStatus: TicketLookupStatus.found,
        lookedUpRecord: sampleRecord,
      ),
    ],
  );
}
