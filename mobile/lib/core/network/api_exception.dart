import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.validationErrors,
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>>? validationErrors;

  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'Koneksi ke server kehabisan waktu. Silakan coba lagi.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message:
              'Tidak dapat terhubung ke server. Periksa koneksi internet Anda atau pastikan backend berjalan.',
        );
      case DioExceptionType.cancel:
        return const ApiException(message: 'Permintaan dibatalkan.');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        String? serverMessage;
        Map<String, List<String>>? fieldErrors;

        if (data is Map<String, dynamic>) {
          if (data['message'] is String && (data['message'] as String).isNotEmpty) {
            serverMessage = data['message'] as String;
          }
          if (data['errors'] is Map<String, dynamic>) {
            fieldErrors = {};
            (data['errors'] as Map<String, dynamic>).forEach((key, value) {
              if (value is List) {
                fieldErrors![key] = value.map((e) => e.toString()).toList();
              }
            });
          }
        }

        if (statusCode == 404) {
          return ApiException(
            message: serverMessage ?? 'Data yang diminta tidak ditemukan.',
            statusCode: statusCode,
          );
        }
        if (statusCode == 429) {
          return ApiException(
            message: serverMessage ??
                'Terlalu banyak permintaan. Silakan tunggu sebentar lalu coba lagi.',
            statusCode: statusCode,
          );
        }
        if (statusCode == 422) {
          final firstError = fieldErrors?.values.expand((e) => e).firstOrNull;
          return ApiException(
            message: firstError ?? serverMessage ?? 'Data yang diisi belum valid.',
            statusCode: statusCode,
            validationErrors: fieldErrors,
          );
        }
        return ApiException(
          message: serverMessage ?? 'Terjadi gangguan pada server ($statusCode).',
          statusCode: statusCode,
          validationErrors: fieldErrors,
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const ApiException(
          message: 'Terjadi kesalahan jaringan yang tidak terduga.',
        );
    }
  }

  @override
  String toString() => message;
}
