import 'package:attendance_mobile/core/network/api_client.dart';
import 'package:attendance_mobile/core/network/base_repository.dart';
import 'package:attendance_mobile/core/constants/app_constants.dart';
import 'package:dio/dio.dart';

class AuthRepository {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String role = 'karyawan',
  }) async {
    try {
      final response = await ApiClient.dio.post(
        AppConstants.login,
        data: {
          'email': email,
          'password': password,
          'role': role,
        },
      );
      return BaseRepository.handleResponse(response);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final response = await ApiClient.dio.post(AppConstants.logout);
      return BaseRepository.handleResponse(response);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        AppConstants.changePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        },
      );
      return BaseRepository.handleResponse(response);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<Map<String, dynamic>> getMe() async {
    try {
      final response = await ApiClient.dio.get(AppConstants.me);
      return BaseRepository.handleResponse(response);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }
}
