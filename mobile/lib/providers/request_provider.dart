import 'package:flutter/foundation.dart';
import 'package:attendance_mobile/core/network/api_exception.dart';
import 'package:attendance_mobile/data/models/announcement_model.dart';
import 'package:attendance_mobile/data/models/leave_request_model.dart';
import 'package:attendance_mobile/data/models/permission_request_model.dart';
import 'package:attendance_mobile/data/repositories/announcement_repository.dart';
import 'package:attendance_mobile/data/repositories/leave_request_repository.dart';
import 'package:attendance_mobile/data/repositories/permission_request_repository.dart';

class RequestProvider extends ChangeNotifier {
  final LeaveRequestRepository _leaveRepo = LeaveRequestRepository();
  final PermissionRequestRepository _permissionRepo =
      PermissionRequestRepository();
  final AnnouncementRepository _announcementRepo = AnnouncementRepository();

  List<LeaveRequestModel> _leaveRequests = [];
  List<PermissionRequestModel> _permissionRequests = [];
  List<AnnouncementModel> _announcements = [];

  // State khusus cuti.
  bool _isLoadingLeave = false;
  bool _isSubmittingLeave = false;
  String? _leaveError;
  String? _submitLeaveError;

  // State khusus izin/sakit.
  bool _isLoadingPermission = false;
  bool _isSubmittingPermission = false;
  String? _permissionError;
  String? _submitPermissionError;

  // State pengumuman (tetap memakai isLoading/error agar layar lama aman).
  bool _isLoading = false;
  String? _error;

  List<LeaveRequestModel> get leaveRequests => _leaveRequests;
  List<PermissionRequestModel> get permissionRequests => _permissionRequests;
  List<AnnouncementModel> get announcements => _announcements;

  bool get isLoadingLeave => _isLoadingLeave;
  bool get isLoadingPermission => _isLoadingPermission;
  bool get isSubmittingLeave => _isSubmittingLeave;
  bool get isSubmittingPermission => _isSubmittingPermission;
  bool get isLoadingRequests => _isLoadingLeave || _isLoadingPermission;
  String? get leaveError => _leaveError;
  String? get permissionError => _permissionError;
  String? get submitLeaveError => _submitLeaveError;
  String? get submitPermissionError => _submitPermissionError;

  bool get isLoading => _isLoading;
  String? get error => _error;

  int get pendingLeaveCount =>
      _leaveRequests.where((item) => item.status == 'pending').length;
  int get approvedLeaveCount =>
      _leaveRequests.where((item) => item.status == 'approved').length;
  int get rejectedLeaveCount =>
      _leaveRequests.where((item) => item.status == 'rejected').length;

  int get pendingPermissionCount =>
      _permissionRequests.where((item) => item.status == 'pending').length;
  int get approvedPermissionCount =>
      _permissionRequests.where((item) => item.status == 'approved').length;
  int get rejectedPermissionCount =>
      _permissionRequests.where((item) => item.status == 'rejected').length;

  int get pendingRequestCount => pendingLeaveCount + pendingPermissionCount;
  int get approvedRequestCount => approvedLeaveCount + approvedPermissionCount;
  int get rejectedRequestCount => rejectedLeaveCount + rejectedPermissionCount;
  int get totalRequestCount =>
      _leaveRequests.length + _permissionRequests.length;

  Future<void> loadLeaveRequests({String status = 'all'}) async {
    _isLoadingLeave = true;
    _leaveError = null;
    notifyListeners();

    try {
      _leaveRequests = await _leaveRepo.getMyLeaveRequests(status: status);
    } catch (e) {
      _leaveError = _messageOf(e);
    } finally {
      _isLoadingLeave = false;
      notifyListeners();
    }
  }

  Future<void> loadPermissionRequests({String status = 'all'}) async {
    _isLoadingPermission = true;
    _permissionError = null;
    notifyListeners();

    try {
      _permissionRequests =
          await _permissionRepo.getMyPermissionRequests(status: status);
    } catch (e) {
      _permissionError = _messageOf(e);
    } finally {
      _isLoadingPermission = false;
      notifyListeners();
    }
  }

  /// Muat cuti dan izin/sakit sekaligus untuk dashboard/pusat pengajuan.
  Future<void> loadRequests() async {
    await Future.wait([
      loadLeaveRequests(),
      loadPermissionRequests(),
    ]);
  }

  Future<void> loadAnnouncements() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _announcements = await _announcementRepo.getAnnouncements();
    } catch (e) {
      _error = _messageOf(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> submitLeaveRequest({
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    _isSubmittingLeave = true;
    _submitLeaveError = null;
    notifyListeners();

    try {
      final leave = await _leaveRepo.submitLeaveRequest(
        startDate: startDate,
        endDate: endDate,
        reason: reason,
      );
      _leaveRequests.insert(0, leave);
      return true;
    } catch (e) {
      _submitLeaveError = _messageOf(e);
      return false;
    } finally {
      _isSubmittingLeave = false;
      notifyListeners();
    }
  }

  Future<bool> submitPermissionRequest({
    required String type,
    required DateTime date,
    required String reason,
  }) async {
    _isSubmittingPermission = true;
    _submitPermissionError = null;
    notifyListeners();

    try {
      final permission = await _permissionRepo.submitPermissionRequest(
        type: type,
        date: date,
        reason: reason,
      );
      _permissionRequests.insert(0, permission);
      return true;
    } catch (e) {
      _submitPermissionError = _messageOf(e);
      return false;
    } finally {
      _isSubmittingPermission = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    _leaveError = null;
    _permissionError = null;
    _submitLeaveError = null;
    _submitPermissionError = null;
    notifyListeners();
  }

  String _messageOf(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }
}
