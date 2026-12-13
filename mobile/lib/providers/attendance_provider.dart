import 'package:flutter/foundation.dart';
import 'package:attendance_mobile/core/network/api_exception.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/data/models/employee_model.dart';
import 'package:attendance_mobile/data/models/office_model.dart';
import 'package:attendance_mobile/data/models/shift_model.dart';
import 'package:attendance_mobile/data/repositories/attendance_repository.dart';

class AttendanceProvider extends ChangeNotifier {
  final AttendanceRepository _repository = AttendanceRepository();

  List<AttendanceModel> _attendances = [];
  List<ShiftModel> _shifts = [];
  OfficeModel _office = OfficeModel.empty;
  bool _isLoading = false;
  String? _error;
  AttendanceModel? _todayAttendance;

  List<AttendanceModel> get attendances => _attendances;
  List<ShiftModel> get shifts => _shifts;
  OfficeModel get office => _office;
  bool get isLoading => _isLoading;
  String? get error => _error;
  AttendanceModel? get todayAttendance => _todayAttendance;

  ShiftModel? shiftById(int? id) {
    if (id == null) return null;
    for (final shift in _shifts) {
      if (shift.id == id) return shift;
    }
    return null;
  }

  /// Shift default karyawan: berdasarkan `shift_id`, lalu nama shift, dan
  /// terakhir shift pertama yang tersedia sebagai fallback.
  ShiftModel? defaultShiftFor(EmployeeModel? employee) {
    final byId = shiftById(employee?.shiftId);
    if (byId != null) return byId;

    final shiftName = employee?.shiftName;
    if (shiftName != null && shiftName.isNotEmpty) {
      for (final shift in _shifts) {
        if (shift.name == shiftName) return shift;
      }
    }
    return _shifts.isEmpty ? null : _shifts.first;
  }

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

    // Daftar shift bukan data kritis untuk riwayat. Jika gagal dimuat,
    // pertahankan daftar lama agar absensi tetap bisa ditampilkan.
    try {
      _shifts = await _repository.getShifts();
    } catch (_) {
      // Diamkan kegagalan shift; pengguna tetap dapat melihat riwayat.
    }

    // Pengaturan kantor juga tidak boleh membuat halaman absensi stuck.
    try {
      _office = await _repository.getOffice();
    } catch (_) {
      // Biarkan pengaturan lama (default) jika endpoint gagal.
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> checkIn({
    required String status,
    required double latitude,
    required double longitude,
    required String photoPath,
    double? accuracy,
    bool isMocked = false,
    int? shiftId,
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
        accuracy: accuracy,
        isMocked: isMocked,
        shiftId: shiftId,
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
    double? accuracy,
    bool isMocked = false,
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
        accuracy: accuracy,
        isMocked: isMocked,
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
