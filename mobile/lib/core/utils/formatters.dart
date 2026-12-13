import 'package:intl/intl.dart';

/// Helper format tanggal/waktu yang tahan terhadap data kosong atau tidak valid.
/// Backend mengirim timestamp dalam UTC, jadi selalu dikonversi ke waktu lokal
/// perangkat sebelum ditampilkan.
class Formatters {
  Formatters._();

  static DateTime? parseLocal(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      return DateTime.parse(value).toLocal();
    } catch (_) {
      return null;
    }
  }

  static String time(String? value) {
    final dateTime = parseLocal(value);
    if (dateTime == null) return '-';
    return DateFormat('HH:mm').format(dateTime);
  }

  static String date(String? value, {String pattern = 'dd MMM yyyy'}) {
    final dateTime = parseLocal(value);
    if (dateTime == null) return '-';
    return DateFormat(pattern, 'id_ID').format(dateTime);
  }

  static String dateFromDateTime(
    DateTime? value, {
    String pattern = 'dd MMM yyyy',
  }) {
    if (value == null) return '-';
    return DateFormat(pattern, 'id_ID').format(value);
  }

  static String dateTime(String? value,
      {String pattern = 'dd MMM yyyy HH:mm'}) {
    final dateTime = parseLocal(value);
    if (dateTime == null) return '-';
    return DateFormat(pattern, 'id_ID').format(dateTime);
  }

  /// Format tanggal yang diterima API (`yyyy-MM-dd`), tanpa komponen waktu.
  static String apiDate(DateTime value) {
    return DateFormat('yyyy-MM-dd').format(value);
  }
}
