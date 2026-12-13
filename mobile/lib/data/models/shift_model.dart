/// Model master shift kerja.
///
/// Backend mengirim jam dalam format `HH:mm:ss`. Model ini menyediakan label
/// `HH:mm` agar tampilan aplikasi konsisten dan mudah dibaca.
class ShiftModel {
  final int id;
  final String name;
  final String startTime;
  final String endTime;
  final int lateTolerance;

  const ShiftModel({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.lateTolerance = 0,
  });

  factory ShiftModel.fromJson(Map<String, dynamic> json) {
    return ShiftModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      lateTolerance: (json['late_tolerance'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'start_time': startTime,
      'end_time': endTime,
      'late_tolerance': lateTolerance,
    };
  }

  static String _hhmm(String value) {
    if (value.length >= 5) return value.substring(0, 5);
    return value;
  }

  String get startLabel => _hhmm(startTime);
  String get endLabel => _hhmm(endTime);

  /// Rentang jam kerja, misalnya `08:00 - 16:00`.
  String get rangeLabel => '$startLabel - $endLabel';

  /// Shift malam melewati tengah malam (jam selesai lebih kecil dari mulai).
  bool get isOvernight =>
      startTime.isNotEmpty &&
      endTime.isNotEmpty &&
      endTime.compareTo(startTime) <= 0;

  /// Label jam selesai dengan penanda hari berikutnya untuk shift malam.
  String get endLabelWithNextDay =>
      isOvernight ? '$endLabel (+1 hari)' : endLabel;

  /// Rentang lengkap yang siap ditampilkan di UI.
  String get displayRange => '$startLabel - $endLabelWithNextDay';

  /// Nama shift tanpa awalan "Shift", misalnya `Pagi`, `Siang`, `Malam`.
  String get shortName =>
      name.startsWith('Shift ') ? name.substring('Shift '.length) : name;
}
