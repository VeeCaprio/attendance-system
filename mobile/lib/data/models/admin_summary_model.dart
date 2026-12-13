import 'package:attendance_mobile/data/models/attendance_model.dart';

/// Ringkasan operasional harian untuk dashboard admin.
class AdminSummary {
  final String date;
  final int totalEmployees;
  final int activeEmployees;
  final int present;
  final int late;
  final int checkedOut;
  final int notCheckedIn;
  final int pendingLeave;
  final int pendingPermission;
  final List<AttendanceModel> todayAttendances;

  const AdminSummary({
    required this.date,
    required this.totalEmployees,
    required this.activeEmployees,
    required this.present,
    required this.late,
    required this.checkedOut,
    required this.notCheckedIn,
    required this.pendingLeave,
    required this.pendingPermission,
    required this.todayAttendances,
  });

  int get pendingTotal => pendingLeave + pendingPermission;

  factory AdminSummary.fromJson(Map<String, dynamic> json) {
    final employees = json['employees'];
    final attendance = json['attendance'];
    final pending = json['pending'];
    final today = json['today_attendances'];

    return AdminSummary(
      date: json['date'] ?? '',
      totalEmployees: employees is Map ? (employees['total'] ?? 0) : 0,
      activeEmployees: employees is Map ? (employees['active'] ?? 0) : 0,
      present: attendance is Map ? (attendance['present'] ?? 0) : 0,
      late: attendance is Map ? (attendance['late'] ?? 0) : 0,
      checkedOut: attendance is Map ? (attendance['checked_out'] ?? 0) : 0,
      notCheckedIn:
          attendance is Map ? (attendance['not_checked_in'] ?? 0) : 0,
      pendingLeave: pending is Map ? (pending['leave'] ?? 0) : 0,
      pendingPermission: pending is Map ? (pending['permission'] ?? 0) : 0,
      todayAttendances: today is List
          ? today
              .whereType<Map<String, dynamic>>()
              .map(AttendanceModel.fromJson)
              .toList()
          : const [],
    );
  }

  static const empty = AdminSummary(
    date: '',
    totalEmployees: 0,
    activeEmployees: 0,
    present: 0,
    late: 0,
    checkedOut: 0,
    notCheckedIn: 0,
    pendingLeave: 0,
    pendingPermission: 0,
    todayAttendances: [],
  );
}
