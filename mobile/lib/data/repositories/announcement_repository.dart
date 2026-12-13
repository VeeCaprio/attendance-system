import 'package:attendance_mobile/core/network/api_client.dart';
import 'package:attendance_mobile/core/network/base_repository.dart';
import 'package:attendance_mobile/core/constants/app_constants.dart';
import 'package:attendance_mobile/data/models/announcement_model.dart';
import 'package:dio/dio.dart';

class AnnouncementRepository {
  Future<List<AnnouncementModel>> getAnnouncements() async {
    try {
      final response = await ApiClient.dio.get(AppConstants.announcements);
      final data = BaseRepository.handleResponse(response);
      final list = data['data'] ?? [];
      return (list as List).map((e) => AnnouncementModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }

  Future<AnnouncementModel> getAnnouncementDetail(int id) async {
    try {
      final response =
          await ApiClient.dio.get(AppConstants.announcementDetail(id));
      final data = BaseRepository.handleResponse(response);
      return AnnouncementModel.fromJson(data['data'] ?? data);
    } on DioException catch (e) {
      throw BaseRepository.handleError(e);
    }
  }
}
