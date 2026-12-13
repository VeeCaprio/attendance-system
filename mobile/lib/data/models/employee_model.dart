class EmployeeModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String? divisionName;
  final int? shiftId;
  final String? shiftName;
  final bool isActive;
  final String? joinDate;
  final int? userId;

  EmployeeModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.divisionName,
    this.shiftId,
    this.shiftName,
    required this.isActive,
    this.joinDate,
    this.userId,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      address: json['address'],
      divisionName: json['division'] ?? json['division_name'],
      shiftId: (json['shift_id'] as num?)?.toInt(),
      shiftName: json['shift'] ?? json['shift_name'],
      isActive: json['is_active'] ?? true,
      joinDate: json['join_date'],
      userId: json['user_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'division_name': divisionName,
      'shift_id': shiftId,
      'shift_name': shiftName,
      'is_active': isActive,
      'join_date': joinDate,
      'user_id': userId,
    };
  }
}
