import 'package:attendance_mobile/core/network/api_client.dart';
import 'package:attendance_mobile/core/network/base_repository.dart';
import 'package:attendance_mobile/core/constants/app_constants.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/permission_request_model.dart';
import 'package:dio/dio.dart';

class PermissionRequestRepository {
  Future<List<PermissionRequestModel>> getMyPermissionRequests({
    String status = 'all',
  }) async {
    try {
      final response = await ApiClient.dio.get(
        AppConstants.permissionRequests,
        queryParameters: {'status': status},
      );
      final data = BaseRepository.handleResponse(response);
      final list = data['data'] ?? [];
      return (list as List)
          .map((e) => PermissionRequestModel.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<PermissionRequestModel> submitPermissionRequest({
    required String type,
    required DateTime date,
    required String reason,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        AppConstants.permissionRequests,
        data: {
          'type': type,
          'date': Formatters.apiDate(date),
          'reason': reason,
        },
      );
      final data = BaseRepository.handleResponse(response);
      return PermissionRequestModel.fromJson(data['data'] ?? data);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<PermissionRequestModel> getPermissionRequestDetail(int id) async {
    try {
      final response =
          await ApiClient.dio.get(AppConstants.permissionRequestDetail(id));
      final data = BaseRepository.handleResponse(response);
      return PermissionRequestModel.fromJson(data['data'] ?? data);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }
}
