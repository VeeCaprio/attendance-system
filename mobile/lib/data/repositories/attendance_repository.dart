import 'package:attendance_mobile/core/network/api_client.dart';
import 'package:attendance_mobile/core/network/base_repository.dart';
import 'package:attendance_mobile/core/constants/app_constants.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/data/models/office_model.dart';
import 'package:attendance_mobile/data/models/shift_model.dart';
import 'package:dio/dio.dart';

class AttendanceRepository {
  Future<List<ShiftModel>> getShifts() async {
    try {
      final response = await ApiClient.dio.get(AppConstants.shifts);
      final data = BaseRepository.handleResponse(response);
      final list = data['data'] ?? const [];
      return (list as List)
          .map((e) => ShiftModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<OfficeModel> getOffice() async {
    try {
      final response = await ApiClient.dio.get(AppConstants.office);
      final data = BaseRepository.handleResponse(response);
      final payload = data['data'];
      if (payload is Map) {
        return OfficeModel.fromJson(Map<String, dynamic>.from(payload));
      }
      return OfficeModel.empty;
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<List<AttendanceModel>> getMyAttendances() async {
    try {
      final response = await ApiClient.dio.get(AppConstants.attendances);
      final data = BaseRepository.handleResponse(response);
      final list = data['data'] ?? data['attendances'] ?? [];
      return (list as List).map((e) => AttendanceModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<AttendanceModel?> getTodayAttendance() async {
    try {
      final response = await ApiClient.dio.get(AppConstants.todayAttendance);
      final data = BaseRepository.handleResponse(response);
      final payload = data['data'];
      if (payload == null) return null;
      return AttendanceModel.fromJson(payload);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<AttendanceModel> checkIn({
    required String status,
    required double latitude,
    required double longitude,
    required String photoPath,
    double? accuracy,
    bool isMocked = false,
    int? shiftId,
    String? notes,
  }) async {
    try {
      final formData = FormData.fromMap({
        'status': status,
        'latitude': latitude,
        'longitude': longitude,
        if (accuracy != null) 'accuracy': accuracy,
        'is_mocked': isMocked,
        'photo': await MultipartFile.fromFile(
          photoPath,
          filename: 'checkin_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
        'notes': notes,
        if (shiftId != null) 'shift_id': shiftId,
        'check_in': DateTime.now().toIso8601String(),
      });
      final response = await ApiClient.dio.post(
        AppConstants.checkIn,
        data: formData,
      );
      final data = BaseRepository.handleResponse(response);
      return AttendanceModel.fromJson(data['data'] ?? data);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<AttendanceModel> checkOut({
    required int attendanceId,
    required double latitude,
    required double longitude,
    required String photoPath,
    double? accuracy,
    bool isMocked = false,
    String? notes,
  }) async {
    try {
      final formData = FormData.fromMap({
        'attendance_id': attendanceId,
        'status': 'pulang',
        'latitude': latitude,
        'longitude': longitude,
        if (accuracy != null) 'accuracy': accuracy,
        'is_mocked': isMocked,
        'photo': await MultipartFile.fromFile(
          photoPath,
          filename: 'checkout_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
        'notes': notes,
        'check_out': DateTime.now().toIso8601String(),
      });
      final response = await ApiClient.dio.post(
        AppConstants.checkOut,
        data: formData,
      );
      final data = BaseRepository.handleResponse(response);
      return AttendanceModel.fromJson(data['data'] ?? data);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<AttendanceModel> getAttendanceDetail(int id) async {
    try {
      final response =
          await ApiClient.dio.get(AppConstants.attendanceDetail(id));
      final data = BaseRepository.handleResponse(response);
      return AttendanceModel.fromJson(data['data'] ?? data);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }
}
