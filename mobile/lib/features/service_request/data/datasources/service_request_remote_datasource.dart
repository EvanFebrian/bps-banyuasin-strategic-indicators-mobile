import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/service_request_entity.dart';
import '../../domain/repositories/service_request_repository.dart';

class ServiceRequestRemoteDataSource implements ServiceRequestRepository {
  const ServiceRequestRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<ServiceRequestRecord> submitRequest(ServiceRequestInput input) async {
    final json = await _apiClient.post(
      '/service-requests',
      data: input.toJson(),
    );
    final raw = json['data'];
    if (raw is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Respons pengiriman permohonan tidak valid.',
      );
    }
    return ServiceRequestRecord.fromJson(raw);
  }

  @override
  Future<ServiceRequestRecord> lookupByTicket(String ticketCode) async {
    final cleanCode = ticketCode.trim().toUpperCase();
    final json = await _apiClient.get('/service-requests/$cleanCode');
    final raw = json['data'];
    if (raw is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Format status tiket tidak valid.',
      );
    }
    return ServiceRequestRecord.fromJson(raw);
  }
}
