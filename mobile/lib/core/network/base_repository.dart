import 'package:dio/dio.dart';
import 'package:attendance_mobile/core/network/api_exception.dart';

abstract class BaseRepository {
  static Map<String, dynamic> handleResponse(Response response) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    }
    throw ApiException(
      statusCode: response.statusCode ?? 500,
      message: 'Format respons tidak valid',
    );
  }

  static ApiException handleError(dynamic error) {
    if (error is DioException) {
      return ApiException.fromDioError(error);
    }
    return ApiException(message: error.toString());
  }
}
