import 'package:equatable/equatable.dart';

class ServiceRequestInput extends Equatable {
  const ServiceRequestInput({
    required this.type,
    required this.fullName,
    required this.email,
    required this.phone,
    this.institution,
    required this.subject,
    required this.description,
    this.preferredDate,
  });

  final String type; // 'audiensi' | 'permohonan_data'
  final String fullName;
  final String email;
  final String phone;
  final String? institution;
  final String subject;
  final String description;
  final String? preferredDate;

  Map<String, dynamic> toJson() => {
        'type': type,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        if (institution != null && institution!.trim().isNotEmpty)
          'institution': institution!.trim(),
        'subject': subject,
        'description': description,
        if (preferredDate != null && preferredDate!.isNotEmpty)
          'preferred_date': preferredDate,
      };

  @override
  List<Object?> get props => [
        type,
        fullName,
        email,
        phone,
        institution,
        subject,
        description,
        preferredDate,
      ];
}

class ServiceRequestRecord extends Equatable {
  const ServiceRequestRecord({
    required this.ticketCode,
    required this.type,
    required this.status,
    this.preferredDate,
  });

  final String ticketCode;
  final String type;
  final String status;
  final String? preferredDate;

  String get typeLabel =>
      type == 'audiensi' ? 'Audiensi' : 'Permohonan Data';

  String get statusLabel {
    switch (status) {
      case 'approved':
      case 'completed':
        return 'Selesai / Disetujui';
      case 'in_progress':
        return 'Sedang Diproses';
      case 'rejected':
        return 'Ditolak';
      default:
        return 'Menunggu Verifikasi';
    }
  }

  factory ServiceRequestRecord.fromJson(Map<String, dynamic> json) {
    return ServiceRequestRecord(
      ticketCode: json['ticket_code']?.toString() ?? '',
      type: json['type']?.toString() ?? 'permohonan_data',
      status: json['status']?.toString() ?? 'pending',
      preferredDate: json['preferred_date']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        ticketCode,
        type,
        status,
        preferredDate,
      ];
}
