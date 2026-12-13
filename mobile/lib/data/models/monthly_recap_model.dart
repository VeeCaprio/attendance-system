/// Rekap absensi bulanan per karyawan dari API admin.
class MonthlyRecapEmployee {
  final int employeeId;
  final String name;
  final String email;
  final String? division;
  final String? shift;
  final int present;
  final int presentWorkingDays;
  final int late;
  final int leave;
  final int permission;
  final int absent;
  final int lateMinutes;
  final int workMinutes;
  final double attendanceRate;

  const MonthlyRecapEmployee({
    required this.employeeId,
    required this.name,
    required this.email,
    this.division,
    this.shift,
    required this.present,
    required this.presentWorkingDays,
    required this.late,
    required this.leave,
    required this.permission,
    required this.absent,
    required this.lateMinutes,
    required this.workMinutes,
    required this.attendanceRate,
  });

  factory MonthlyRecapEmployee.fromJson(Map<String, dynamic> json) {
    final employee = json['employee'];
    final profile = employee is Map ? Map<String, dynamic>.from(employee) : {};
    return MonthlyRecapEmployee(
      employeeId: (profile['id'] as num?)?.toInt() ?? 0,
      name: profile['name']?.toString() ?? 'Karyawan',
      email: profile['email']?.toString() ?? '',
      division: profile['division']?.toString(),
      shift: profile['shift']?.toString(),
      present: (json['present'] as num?)?.toInt() ?? 0,
      presentWorkingDays:
          (json['present_working_days'] as num?)?.toInt() ?? 0,
      late: (json['late'] as num?)?.toInt() ?? 0,
      leave: (json['leave'] as num?)?.toInt() ?? 0,
      permission: (json['permission'] as num?)?.toInt() ?? 0,
      absent: (json['absent'] as num?)?.toInt() ?? 0,
      lateMinutes: (json['late_minutes'] as num?)?.toInt() ?? 0,
      workMinutes: (json['work_minutes'] as num?)?.toInt() ?? 0,
      attendanceRate:
          (json['attendance_rate'] as num?)?.toDouble() ?? 0.0,
    );
  }

  double get workHours => workMinutes / 60;
}

class MonthlyRecap {
  final String month;
  final String periodStart;
  final String periodEnd;
  final int workingDays;
  final List<String> holidays;
  final List<MonthlyRecapEmployee> employees;
  final int totalEmployees;
  final int totalPresent;
  final int totalLate;
  final int totalLeave;
  final int totalPermission;
  final int totalAbsent;
  final int totalLateMinutes;
  final int totalWorkMinutes;

  const MonthlyRecap({
    required this.month,
    required this.periodStart,
    required this.periodEnd,
    required this.workingDays,
    required this.holidays,
    required this.employees,
    required this.totalEmployees,
    required this.totalPresent,
    required this.totalLate,
    required this.totalLeave,
    required this.totalPermission,
    required this.totalAbsent,
    required this.totalLateMinutes,
    required this.totalWorkMinutes,
  });

  factory MonthlyRecap.fromJson(Map<String, dynamic> json) {
    final period = json['period'];
    final totals = json['totals'];
    final periodMap = period is Map ? Map<String, dynamic>.from(period) : {};
    final totalsMap = totals is Map ? Map<String, dynamic>.from(totals) : {};
    final list = json['employees'];
    return MonthlyRecap(
      month: json['month']?.toString() ?? '',
      periodStart: periodMap['start']?.toString() ?? '',
      periodEnd: periodMap['end']?.toString() ?? '',
      workingDays: (json['working_days'] as num?)?.toInt() ?? 0,
      holidays: (json['holidays'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      employees: list is List
          ? list
              .whereType<Map>()
              .map((e) =>
                  MonthlyRecapEmployee.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      totalEmployees: (totalsMap['employees'] as num?)?.toInt() ?? 0,
      totalPresent: (totalsMap['present'] as num?)?.toInt() ?? 0,
      totalLate: (totalsMap['late'] as num?)?.toInt() ?? 0,
      totalLeave: (totalsMap['leave'] as num?)?.toInt() ?? 0,
      totalPermission: (totalsMap['permission'] as num?)?.toInt() ?? 0,
      totalAbsent: (totalsMap['absent'] as num?)?.toInt() ?? 0,
      totalLateMinutes: (totalsMap['late_minutes'] as num?)?.toInt() ?? 0,
      totalWorkMinutes: (totalsMap['work_minutes'] as num?)?.toInt() ?? 0,
    );
  }

  static const empty = MonthlyRecap(
    month: '',
    periodStart: '',
    periodEnd: '',
    workingDays: 0,
    holidays: [],
    employees: [],
    totalEmployees: 0,
    totalPresent: 0,
    totalLate: 0,
    totalLeave: 0,
    totalPermission: 0,
    totalAbsent: 0,
    totalLateMinutes: 0,
    totalWorkMinutes: 0,
  );
}
