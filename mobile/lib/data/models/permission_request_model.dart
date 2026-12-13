class PermissionRequestModel {
  final int id;
  final int employeeId;
  final String type; // 'izin' or 'sakit'
  final DateTime date;
  final String reason;
  final String status;
  final String? employeeName;
  final String? employeeDivision;
  final String? createdAt;
  final String? updatedAt;

  PermissionRequestModel({
    required this.id,
    required this.employeeId,
    required this.type,
    required this.date,
    required this.reason,
    required this.status,
    this.employeeName,
    this.employeeDivision,
    this.createdAt,
    this.updatedAt,
  });

  factory PermissionRequestModel.fromJson(Map<String, dynamic> json) {
    final employee = json['employee'];
    return PermissionRequestModel(
      id: json['id'] ?? 0,
      employeeId: json['employee_id'] ?? 0,
      type: json['type'] ?? 'izin',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      reason: json['reason'] ?? '',
      status: json['status'] ?? 'pending',
      employeeName: employee is Map ? employee['name'] : null,
      employeeDivision: employee is Map ? employee['division'] : null,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'type': type,
      'date': date.toIso8601String(),
      'reason': reason,
      'status': status,
    };
  }
}
