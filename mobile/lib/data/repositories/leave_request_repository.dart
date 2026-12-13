import 'package:attendance_mobile/core/network/api_client.dart';
import 'package:attendance_mobile/core/network/base_repository.dart';
import 'package:attendance_mobile/core/constants/app_constants.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/leave_request_model.dart';
import 'package:dio/dio.dart';

class LeaveRequestRepository {
  Future<List<LeaveRequestModel>> getMyLeaveRequests({
    String status = 'all',
  }) async {
    try {
      final response = await ApiClient.dio.get(
        AppConstants.leaveRequests,
        queryParameters: {'status': status},
      );
      final data = BaseRepository.handleResponse(response);
      final list = data['data'] ?? [];
      return (list as List).map((e) => LeaveRequestModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<LeaveRequestModel> submitLeaveRequest({
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        AppConstants.leaveRequests,
        data: {
          'start_date': Formatters.apiDate(startDate),
          'end_date': Formatters.apiDate(endDate),
          'reason': reason,
        },
      );
      final data = BaseRepository.handleResponse(response);
      return LeaveRequestModel.fromJson(data['data'] ?? data);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<LeaveRequestModel> getLeaveRequestDetail(int id) async {
    try {
      final response =
          await ApiClient.dio.get(AppConstants.leaveRequestDetail(id));
      final data = BaseRepository.handleResponse(response);
      return LeaveRequestModel.fromJson(data['data'] ?? data);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }
}
