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
  final String? checkOutPhoto;
  final double? checkInLatitude;
  final double? checkInLongitude;
  final double? checkInAccuracy;
  final double? checkInDistance;
  final bool checkInMocked;
  final double? checkOutLatitude;
  final double? checkOutLongitude;
  final double? checkOutAccuracy;
  final double? checkOutDistance;
  final bool checkOutMocked;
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
    this.checkOutPhoto,
    this.checkInLatitude,
    this.checkInLongitude,
    this.checkInAccuracy,
    this.checkInDistance,
    this.checkInMocked = false,
    this.checkOutLatitude,
    this.checkOutLongitude,
    this.checkOutAccuracy,
    this.checkOutDistance,
    this.checkOutMocked = false,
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
      checkOutPhoto: json['check_out_photo'],
      checkInLatitude: (json['check_in_latitude'] as num?)?.toDouble(),
      checkInLongitude: (json['check_in_longitude'] as num?)?.toDouble(),
      checkInAccuracy: (json['check_in_accuracy'] as num?)?.toDouble(),
      checkInDistance: (json['check_in_distance'] as num?)?.toDouble(),
      checkInMocked: json['check_in_mocked'] == true,
      checkOutLatitude: (json['check_out_latitude'] as num?)?.toDouble(),
      checkOutLongitude: (json['check_out_longitude'] as num?)?.toDouble(),
      checkOutAccuracy: (json['check_out_accuracy'] as num?)?.toDouble(),
      checkOutDistance: (json['check_out_distance'] as num?)?.toDouble(),
      checkOutMocked: json['check_out_mocked'] == true,
      employeeName: employee is Map ? employee['name'] : null,
      employeeDivision: employee is Map ? employee['division'] : null,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  /// Rentang jam shift siap tampil, misalnya `08:00 - 16:00`,
  /// atau `21:00 - 05:00 (+1 hari)` untuk shift malam.
  String get shiftRangeLabel => shift?.displayRange ?? '-';

  bool get hasLocationEvidence =>
      checkInLatitude != null ||
      checkInLongitude != null ||
      checkOutLatitude != null ||
      checkOutLongitude != null;

  String get checkInLocationLabel {
    if (checkInLatitude == null || checkInLongitude == null) return '-';
    return '${checkInLatitude!.toStringAsFixed(6)}, '
        '${checkInLongitude!.toStringAsFixed(6)}';
  }

  String get checkOutLocationLabel {
    if (checkOutLatitude == null || checkOutLongitude == null) return '-';
    return '${checkOutLatitude!.toStringAsFixed(6)}, '
        '${checkOutLongitude!.toStringAsFixed(6)}';
  }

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
      'check_out_photo': checkOutPhoto,
      'check_in_latitude': checkInLatitude,
      'check_in_longitude': checkInLongitude,
      'check_in_accuracy': checkInAccuracy,
      'check_in_distance': checkInDistance,
      'check_in_mocked': checkInMocked,
      'check_out_latitude': checkOutLatitude,
      'check_out_longitude': checkOutLongitude,
      'check_out_accuracy': checkOutAccuracy,
      'check_out_distance': checkOutDistance,
      'check_out_mocked': checkOutMocked,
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
