import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('apiDate hanya mengirim tanggal tanpa komponen waktu', () {
    final value = DateTime(2026, 12, 15, 13, 45, 30, 125);

    expect(Formatters.apiDate(value), '2026-12-15');
  });
}
