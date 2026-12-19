import '../entities/service_request_entity.dart';

abstract class ServiceRequestRepository {
  Future<ServiceRequestRecord> submitRequest(ServiceRequestInput input);
  Future<ServiceRequestRecord> lookupByTicket(String ticketCode);
}
