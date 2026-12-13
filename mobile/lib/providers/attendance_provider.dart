import 'package:flutter/foundation.dart';
import 'package:attendance_mobile/core/network/api_exception.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/data/repositories/attendance_repository.dart';

class AttendanceProvider extends ChangeNotifier {
  final AttendanceRepository _repository = AttendanceRepository();

  List<AttendanceModel> _attendances = [];
  bool _isLoading = false;
  String? _error;
  AttendanceModel? _todayAttendance;

  List<AttendanceModel> get attendances => _attendances;
  bool get isLoading => _isLoading;
  String? get error => _error;
  AttendanceModel? get todayAttendance => _todayAttendance;

  Future<void> loadAttendances() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _attendances = await _repository.getMyAttendances();
      // Jangan asumsikan item pertama adalah hari ini. Ambil khusus dari
      // /attendances/today agar status check-in/out selalu akurat.
      _todayAttendance = await _repository.getTodayAttendance();
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> checkIn({
    required String status,
    required double latitude,
    required double longitude,
    required String photoPath,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final attendance = await _repository.checkIn(
        status: status,
        latitude: latitude,
        longitude: longitude,
        photoPath: photoPath,
        notes: notes,
      );
      _attendances.insert(0, attendance);
      _todayAttendance = attendance;
      return true;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> checkOut({
    required int attendanceId,
    required double latitude,
    required double longitude,
    required String photoPath,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final attendance = await _repository.checkOut(
        attendanceId: attendanceId,
        latitude: latitude,
        longitude: longitude,
        photoPath: photoPath,
        notes: notes,
      );
      final index = _attendances.indexWhere((a) => a.id == attendanceId);
      if (index != -1) {
        _attendances[index] = attendance;
      }
      _todayAttendance = attendance;
      return true;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
