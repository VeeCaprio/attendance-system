import 'package:attendance_mobile/data/models/shift_model.dart';

class AttendanceModel {
  final int id;
  final int employeeId;
  final int? shiftId;
  final String? shiftName;
  final ShiftModel? shift;
  final String date;
  final String? checkIn;
  final String? checkOut;
  final String status;
  final bool isLate;
  final int? lateDuration;
  final int? workDuration;
  final String? notes;
  final String? photo;
  final String? employeeName;
  final String? employeeDivision;
  final String? createdAt;
  final String? updatedAt;

  AttendanceModel({
    required this.id,
    required this.employeeId,
    this.shiftId,
    this.shiftName,
    this.shift,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
    required this.isLate,
    this.lateDuration,
    this.workDuration,
    this.notes,
    this.photo,
    this.employeeName,
    this.employeeDivision,
    this.createdAt,
    this.updatedAt,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    final employee = json['employee'];
    final shiftJson = json['shift'];
    return AttendanceModel(
      id: json['id'] ?? 0,
      employeeId: json['employee_id'] ?? 0,
      shiftId: (json['shift_id'] as num?)?.toInt() ??
          (shiftJson is Map ? (shiftJson['id'] as num?)?.toInt() : null),
      shiftName: shiftJson is Map
          ? shiftJson['name']
          : (shiftJson ?? json['shift_name']),
      shift: shiftJson is Map
          ? ShiftModel.fromJson(Map<String, dynamic>.from(shiftJson))
          : null,
      date: json['date'] ?? '',
      checkIn: json['check_in'],
      checkOut: json['check_out'],
      status: json['status'] ?? 'hadir',
      isLate: json['is_late'] ?? false,
      lateDuration: json['late_duration'],
      workDuration: json['work_duration'],
      notes: json['notes'],
      photo: json['photo'],
      employeeName: employee is Map ? employee['name'] : null,
      employeeDivision: employee is Map ? employee['division'] : null,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  /// Rentang jam shift siap tampil, misalnya `08:00 - 16:00`,
  /// atau `21:00 - 05:00 (+1 hari)` untuk shift malam.
  String get shiftRangeLabel => shift?.displayRange ?? '-';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'shift_id': shiftId,
      'date': date,
      'check_in': checkIn,
      'check_out': checkOut,
      'status': status,
      'is_late': isLate,
      'late_duration': lateDuration,
      'work_duration': workDuration,
      'notes': notes,
      'photo': photo,
      'employee_name': employeeName,
      'employee_division': employeeDivision,
    };
  }
}

class AttendanceSummary {
  final int totalAttendances;
  final int present;
  final int late;
  final int absent;
  final String? lastCheckIn;

  AttendanceSummary({
    required this.totalAttendances,
    required this.present,
    required this.late,
    required this.absent,
    this.lastCheckIn,
  });

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      totalAttendances: json['total_attendances'] ?? 0,
      present: json['present'] ?? 0,
      late: json['late'] ?? 0,
      absent: json['absent'] ?? 0,
      lastCheckIn: json['last_check_in'],
    );
  }
}
