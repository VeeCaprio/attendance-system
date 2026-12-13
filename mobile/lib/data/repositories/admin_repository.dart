import 'package:attendance_mobile/core/constants/app_constants.dart';
import 'package:attendance_mobile/core/network/api_client.dart';
import 'package:attendance_mobile/core/network/base_repository.dart';
import 'package:attendance_mobile/data/models/admin_summary_model.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/data/models/leave_request_model.dart';
import 'package:attendance_mobile/data/models/monthly_recap_model.dart';
import 'package:attendance_mobile/data/models/permission_request_model.dart';
import 'package:dio/dio.dart';

/// Akses endpoint admin: monitoring organisasi dan persetujuan pengajuan.
class AdminRepository {
  Future<AdminSummary> getSummary() async {
    try {
      final response = await ApiClient.dio.get(AppConstants.adminSummary);
      final data = BaseRepository.handleResponse(response);
      final payload = data['data'];
      if (payload is! Map<String, dynamic>) {
        throw Exception('Ringkasan admin tidak valid');
      }
      return AdminSummary.fromJson(payload);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<MonthlyRecap> getMonthlyRecap({
    required int month,
    required int year,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        AppConstants.adminRecap,
        queryParameters: {'month': month, 'year': year},
      );
      final data = BaseRepository.handleResponse(response);
      final payload = data['data'];
      if (payload is! Map) {
        throw Exception('Rekap bulanan tidak valid');
      }
      return MonthlyRecap.fromJson(Map<String, dynamic>.from(payload));
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<List<AttendanceModel>> getAttendances({String? date}) async {    try {
      final response = await ApiClient.dio.get(
        AppConstants.adminAttendances,
        queryParameters: {
          if (date != null && date.isNotEmpty) 'date': date,
        },
      );
      final data = BaseRepository.handleResponse(response);
      final list = data['data'] ?? [];
      return (list as List)
          .whereType<Map<String, dynamic>>()
          .map(AttendanceModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<List<LeaveRequestModel>> getLeaveRequests({
    String status = 'pending',
  }) async {
    try {
      final response = await ApiClient.dio.get(
        AppConstants.adminLeaveRequests,
        queryParameters: {'status': status},
      );
      final data = BaseRepository.handleResponse(response);
      final list = data['data'] ?? [];
      return (list as List)
          .whereType<Map<String, dynamic>>()
          .map(LeaveRequestModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<List<PermissionRequestModel>> getPermissionRequests({
    String status = 'pending',
  }) async {
    try {
      final response = await ApiClient.dio.get(
        AppConstants.adminPermissionRequests,
        queryParameters: {'status': status},
      );
      final data = BaseRepository.handleResponse(response);
      final list = data['data'] ?? [];
      return (list as List)
          .whereType<Map<String, dynamic>>()
          .map(PermissionRequestModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<void> reviewLeaveRequest(int id, String status) async {
    try {
      await ApiClient.dio.patch(
        AppConstants.adminLeaveStatus(id),
        data: {'status': status},
      );
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<void> reviewPermissionRequest(int id, String status) async {
    try {
      await ApiClient.dio.patch(
        AppConstants.adminPermissionStatus(id),
        data: {'status': status},
      );
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }
}
