import 'package:flutter/foundation.dart';
import 'package:attendance_mobile/core/network/api_exception.dart';
import 'package:attendance_mobile/data/models/admin_summary_model.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/data/models/leave_request_model.dart';
import 'package:attendance_mobile/data/models/monthly_recap_model.dart';
import 'package:attendance_mobile/data/models/permission_request_model.dart';
import 'package:attendance_mobile/data/repositories/admin_repository.dart';

/// State untuk fitur admin: ringkasan, monitoring absensi, dan persetujuan.
class AdminProvider extends ChangeNotifier {
  final AdminRepository _repository = AdminRepository();

  AdminSummary _summary = AdminSummary.empty;
  MonthlyRecap _recap = MonthlyRecap.empty;
  List<AttendanceModel> _attendances = [];
  List<LeaveRequestModel> _leaveRequests = [];
  List<PermissionRequestModel> _permissionRequests = [];

  bool _isLoadingSummary = false;
  bool _isLoadingRecap = false;
  bool _isLoadingAttendances = false;
  bool _isLoadingLeave = false;
  bool _isLoadingPermission = false;
  String? _summaryError;
  String? _recapError;
  String? _attendancesError;
  String? _leaveError;
  String? _permissionError;
  String? _processingKey;
  String? _actionError;
  String _leaveFilter = 'pending';
  String _permissionFilter = 'pending';

  AdminSummary get summary => _summary;
  MonthlyRecap get recap => _recap;
  List<AttendanceModel> get attendances => _attendances;
  List<LeaveRequestModel> get leaveRequests => _leaveRequests;
  List<PermissionRequestModel> get permissionRequests => _permissionRequests;

  bool get isLoadingSummary => _isLoadingSummary;
  bool get isLoadingRecap => _isLoadingRecap;
  bool get isLoadingAttendances => _isLoadingAttendances;
  bool get isLoadingLeave => _isLoadingLeave;
  bool get isLoadingPermission => _isLoadingPermission;
  String? get summaryError => _summaryError;
  String? get recapError => _recapError;
  String? get attendancesError => _attendancesError;
  String? get leaveError => _leaveError;
  String? get permissionError => _permissionError;
  String? get actionError => _actionError;
  String get leaveFilter => _leaveFilter;
  String get permissionFilter => _permissionFilter;

  bool isProcessing(String type, int id) => _processingKey == '$type-$id';

  static String todayParam() =>
      DateTime.now().toIso8601String().substring(0, 10);

  Future<void> loadSummary() async {
    _isLoadingSummary = true;
    _summaryError = null;
    notifyListeners();

    try {
      _summary = await _repository.getSummary();
    } catch (e) {
      _summaryError = _messageOf(e);
    } finally {
      _isLoadingSummary = false;
      notifyListeners();
    }
  }

  Future<void> loadAttendances({String? date}) async {    _isLoadingAttendances = true;
    _attendancesError = null;
    notifyListeners();

    try {
      _attendances = await _repository.getAttendances(
        date: date ?? todayParam(),
      );
    } catch (e) {
      _attendancesError = _messageOf(e);
    } finally {
      _isLoadingAttendances = false;
      notifyListeners();
    }
  }

  Future<void> loadRecap({required int month, required int year}) async {
    _isLoadingRecap = true;
    _recapError = null;
    notifyListeners();

    try {
      _recap = await _repository.getMonthlyRecap(month: month, year: year);
    } catch (e) {
      _recapError = _messageOf(e);
    } finally {
      _isLoadingRecap = false;
      notifyListeners();
    }
  }

  Future<void> loadLeaveRequests({String? status}) async {
    if (status != null && status != _leaveFilter) {
      _leaveFilter = status;
      _leaveRequests = [];
    }
    _isLoadingLeave = true;
    _leaveError = null;
    notifyListeners();

    try {
      _leaveRequests = await _repository.getLeaveRequests(status: _leaveFilter);
    } catch (e) {
      _leaveError = _messageOf(e);
    } finally {
      _isLoadingLeave = false;
      notifyListeners();
    }
  }

  Future<void> loadPermissionRequests({String? status}) async {
    if (status != null && status != _permissionFilter) {
      _permissionFilter = status;
      _permissionRequests = [];
    }
    _isLoadingPermission = true;
    _permissionError = null;
    notifyListeners();

    try {
      _permissionRequests =
          await _repository.getPermissionRequests(status: _permissionFilter);
    } catch (e) {
      _permissionError = _messageOf(e);
    } finally {
      _isLoadingPermission = false;
      notifyListeners();
    }
  }

  Future<void> loadPendingRequests() async {
    await Future.wait([
      loadLeaveRequests(status: _leaveFilter),
      loadPermissionRequests(status: _permissionFilter),
    ]);
  }

  Future<bool> reviewLeaveRequest(int id, String status) async {
    return _runReview('leave', id, () async {
      await _repository.reviewLeaveRequest(id, status);
      await loadLeaveRequests();
    });
  }

  Future<bool> reviewPermissionRequest(int id, String status) async {
    return _runReview('permission', id, () async {
      await _repository.reviewPermissionRequest(id, status);
      await loadPermissionRequests();
    });
  }

  Future<bool> _runReview(
    String type,
    int id,
    Future<void> Function() action,
  ) async {
    if (_processingKey != null) return false;
    _processingKey = '$type-$id';
    _actionError = null;
    notifyListeners();

    try {
      await action();
      // Muat ulang ringkasan agar angka "menunggu" langsung akurat.
      await loadSummary();
      return true;
    } catch (e) {
      _actionError = _messageOf(e);
      return false;
    } finally {
      _processingKey = null;
      notifyListeners();
    }
  }

  void clearActionError() {
    _actionError = null;
    notifyListeners();
  }

  String _messageOf(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }
}
