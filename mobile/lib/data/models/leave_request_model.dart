class LeaveRequestModel {
  final int id;
  final int employeeId;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status;
  final String? employeeName;
  final String? employeeDivision;
  final String? createdAt;
  final String? updatedAt;

  LeaveRequestModel({
    required this.id,
    required this.employeeId,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.employeeName,
    this.employeeDivision,
    this.createdAt,
    this.updatedAt,
  });

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    final employee = json['employee'];
    return LeaveRequestModel(
      id: json['id'] ?? 0,
      employeeId: json['employee_id'] ?? 0,
      startDate: DateTime.parse(
          json['start_date'] ?? DateTime.now().toIso8601String()),
      endDate:
          DateTime.parse(json['end_date'] ?? DateTime.now().toIso8601String()),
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
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'reason': reason,
      'status': status,
    };
  }
}
