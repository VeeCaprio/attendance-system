class ShiftModel {
  final int id;
  final String name;
  final String startTime;
  final String endTime;
  final int lateTolerance;

  ShiftModel({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.lateTolerance,
  });

  factory ShiftModel.fromJson(Map<String, dynamic> json) {
    return ShiftModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      lateTolerance: json['late_tolerance'] ?? 0,
    );
  }
}

class DivisionModel {
  final int id;
  final String name;
  final String? description;

  DivisionModel({
    required this.id,
    required this.name,
    this.description,
  });

  factory DivisionModel.fromJson(Map<String, dynamic> json) {
    return DivisionModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
    );
  }
}
