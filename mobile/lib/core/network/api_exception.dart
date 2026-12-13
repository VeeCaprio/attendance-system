import 'package:dio/dio.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final dynamic data;

  ApiException({
    this.statusCode,
    required this.message,
    this.data,
  });

  factory ApiException.fromDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          statusCode: 408,
          message: 'Waktu permintaan habis. Silakan coba lagi.',
          data: error.error,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          statusCode: 0,
          message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
          data: error.error,
        );
      case DioExceptionType.badResponse:
        final response = error.response;
        final statusCode = response?.statusCode ?? 500;
        String msg = 'Terjadi kesalahan server.';

        if (response?.data != null) {
          final data = response!.data;
          if (data is Map<String, dynamic>) {
            msg = data['message'] ?? msg;
          } else if (data is String) {
            // Jika response adalah HTML (misal 404 Apache), jangan tampilkan mentah
            msg = 'Server tidak merespons dengan benar (HTTP $statusCode).';
          }
        }

        return ApiException(
          statusCode: statusCode,
          message: msg,
          data: response?.data,
        );
      default:
        return ApiException(
          message: 'Terjadi kesalahan tak terduga: ${error.message}',
          data: error.error,
        );
    }
  }

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}
