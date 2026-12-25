import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/local_cache_service.dart';
import '../../domain/entities/service_request_entity.dart';
import '../../domain/repositories/service_request_repository.dart';

enum ServiceRequestStatus { initial, submitting, submitted, failure }

enum TicketLookupStatus { initial, loading, found, failure }

class ServiceRequestState extends Equatable {
  const ServiceRequestState({
    this.submitStatus = ServiceRequestStatus.initial,
    this.submittedRecord,
    this.submitError,
    this.lookupStatus = TicketLookupStatus.initial,
    this.lookedUpRecord,
    this.lookupError,
    this.recentTickets = const [],
  });

  final ServiceRequestStatus submitStatus;
  final ServiceRequestRecord? submittedRecord;
  final String? submitError;
  final TicketLookupStatus lookupStatus;
  final ServiceRequestRecord? lookedUpRecord;
  final String? lookupError;
  final List<String> recentTickets;

  ServiceRequestState copyWith({
    ServiceRequestStatus? submitStatus,
    ServiceRequestRecord? submittedRecord,
    String? submitError,
    bool clearSubmitted = false,
    TicketLookupStatus? lookupStatus,
    ServiceRequestRecord? lookedUpRecord,
    String? lookupError,
    List<String>? recentTickets,
  }) {
    return ServiceRequestState(
      submitStatus: submitStatus ?? this.submitStatus,
      submittedRecord:
          clearSubmitted ? null : (submittedRecord ?? this.submittedRecord),
      submitError: submitError,
      lookupStatus: lookupStatus ?? this.lookupStatus,
      lookedUpRecord: lookedUpRecord ?? this.lookedUpRecord,
      lookupError: lookupError,
      recentTickets: recentTickets ?? this.recentTickets,
    );
  }

  @override
  List<Object?> get props => [
        submitStatus,
        submittedRecord,
        submitError,
        lookupStatus,
        lookedUpRecord,
        lookupError,
        recentTickets,
      ];
}

class ServiceRequestCubit extends Cubit<ServiceRequestState> {
  ServiceRequestCubit(this._repository, {LocalCacheService? cacheService})
      : _cacheService = cacheService,
        super(
          ServiceRequestState(
            recentTickets: cacheService?.getRecentTickets() ?? const [],
          ),
        );

  final ServiceRequestRepository _repository;
  final LocalCacheService? _cacheService;

  Future<void> submit(ServiceRequestInput input) async {
    emit(state.copyWith(
      submitStatus: ServiceRequestStatus.submitting,
      submitError: null,
    ));
    try {
      final record = await _repository.submitRequest(input);
      final updatedTickets =
          _cacheService != null && record.ticketCode.isNotEmpty
              ? await _cacheService.saveRecentTicket(record.ticketCode)
              : state.recentTickets;
      emit(state.copyWith(
        submitStatus: ServiceRequestStatus.submitted,
        submittedRecord: record,
        recentTickets: updatedTickets,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        submitStatus: ServiceRequestStatus.failure,
        submitError: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        submitStatus: ServiceRequestStatus.failure,
        submitError: 'Gagal mengirim permohonan. Silakan coba lagi.',
      ));
    }
  }

  Future<void> lookupTicket(String ticketCode) async {
    final code = ticketCode.trim();
    if (code.isEmpty) return;
    emit(state.copyWith(
      lookupStatus: TicketLookupStatus.loading,
      lookupError: null,
    ));
    try {
      final record = await _repository.lookupByTicket(code);
      final updatedTickets =
          _cacheService != null && record.ticketCode.isNotEmpty
              ? await _cacheService.saveRecentTicket(record.ticketCode)
              : state.recentTickets;
      emit(state.copyWith(
        lookupStatus: TicketLookupStatus.found,
        lookedUpRecord: record,
        recentTickets: updatedTickets,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        lookupStatus: TicketLookupStatus.failure,
        lookupError: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        lookupStatus: TicketLookupStatus.failure,
        lookupError: 'Gagal memeriksa status tiket.',
      ));
    }
  }

  void resetForm() {
    emit(state.copyWith(
      submitStatus: ServiceRequestStatus.initial,
      clearSubmitted: true,
      submitError: null,
    ));
  }
}
