import 'package:bps_banyuasin_mobile/core/storage/local_cache_service.dart';
import 'package:bps_banyuasin_mobile/core/theme/app_theme.dart';
import 'package:bps_banyuasin_mobile/features/service_request/domain/entities/service_request_entity.dart';
import 'package:bps_banyuasin_mobile/features/service_request/domain/repositories/service_request_repository.dart';
import 'package:bps_banyuasin_mobile/features/service_request/presentation/cubit/service_request_cubit.dart';
import 'package:bps_banyuasin_mobile/features/service_request/presentation/pages/service_request_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockServiceRequestRepository extends Mock
    implements ServiceRequestRepository {}

void main() {
  late MockServiceRequestRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const ServiceRequestInput(
        type: 'permohonan_data',
        fullName: 'Dummy',
        email: 'dummy@example.com',
        phone: '081234567890',
        subject: 'Dummy',
        description: 'Dummy',
      ),
    );
  });

  setUp(() {
    repository = MockServiceRequestRepository();
  });

  testWidgets(
      'requires confirmation dialog before submitting and renders cleanly on 360x640 with 1.5x font',
      (tester) async {
    when(() => repository.submitRequest(any())).thenAnswer(
      (_) async => const ServiceRequestRecord(
        ticketCode: 'BPS-1607-20270105-XYZ9876543',
        type: 'permohonan_data',
        status: 'pending',
      ),
    );

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = ServiceRequestCubit(repository);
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
            child: const ServiceRequestPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Nama Lengkap *'),
      250,
      scrollable: listScrollable.first,
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Budi Santoso');
    await tester.enterText(fields.at(1), 'budi@example.com');
    await tester.enterText(fields.at(2), '081234567890');
    await tester.enterText(fields.at(4), 'Data Penduduk');
    await tester.enterText(fields.at(5), 'Mohon data penduduk per kecamatan.');
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Kirim Pengajuan'),
      250,
      scrollable: listScrollable.first,
    );
    await tester.ensureVisible(find.text('Kirim Pengajuan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim Pengajuan'));
    await tester.pumpAndSettle();

    // Dialog konfirmasi wajib muncul dan submit belum dipanggil
    expect(find.text('Kirim Pengajuan Layanan?'), findsOneWidget);
    verifyNever(() => repository.submitRequest(any()));

    // Batal dulu
    await tester.ensureVisible(find.text('Periksa Lagi'));
    await tester.tap(find.text('Periksa Lagi'));
    await tester.pumpAndSettle();
    verifyNever(() => repository.submitRequest(any()));

    // Kirim ulang lalu konfirmasi
    await tester.ensureVisible(find.text('Kirim Pengajuan'));
    await tester.tap(find.text('Kirim Pengajuan'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ya, Kirim Sekarang'));
    await tester.tap(find.text('Ya, Kirim Sekarang'));
    await tester.pumpAndSettle();

    verify(() => repository.submitRequest(any())).called(1);
    await tester.scrollUntilVisible(
      find.text('Pengajuan Berhasil Terkirim'),
      -250,
      scrollable: listScrollable.first,
    );
    expect(find.text('Pengajuan Berhasil Terkirim'), findsOneWidget);
    expect(find.text('BPS-1607-20270105-XYZ9876543'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'renders ticket lookup and recent tickets cleanly in Dark Mode on 360x640 with 1.5x font',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'recent_service_tickets': ['BPS-1607-20270105-ABC1234567'],
    });
    final prefs = await SharedPreferences.getInstance();
    final cache = LocalCacheService(prefs);

    when(() => repository.lookupByTicket('BPS-1607-20270105-ABC1234567'))
        .thenAnswer(
      (_) async => const ServiceRequestRecord(
        ticketCode: 'BPS-1607-20270105-ABC1234567',
        type: 'audiensi',
        status: 'in_progress',
        preferredDate: '2027-01-10',
      ),
    );

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = ServiceRequestCubit(repository, cacheService: cache);
    addTearDown(cubit.close);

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
            child: const ServiceRequestPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('BPS-1607-20270105-ABC1234567'),
      300,
      scrollable: listScrollable.first,
    );
    await tester.ensureVisible(find.text('BPS-1607-20270105-ABC1234567'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BPS-1607-20270105-ABC1234567'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Sedang Diproses'),
      250,
      scrollable: listScrollable.first,
    );
    expect(find.text('Sedang Diproses'), findsOneWidget);
    expect(find.text('Tanggal Audiensi: 2027-01-10'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
