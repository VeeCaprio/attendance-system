import 'package:attendance_mobile/core/storage/secure_storage.dart';
import 'package:attendance_mobile/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> waitForText(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Tidak menemukan widget: $finder');
}

Future<void> waitForAnyText(
  WidgetTester tester,
  List<String> texts, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (texts.any((text) => find.text(text).evaluate().isNotEmpty)) return;
  }
  fail('Tidak menemukan salah satu teks: $texts');
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await waitForText(tester, finder, timeout: const Duration(seconds: 10));
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> tapLastText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await waitForText(tester, finder, timeout: const Duration(seconds: 10));
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> scrollTo(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  final scrollable = find.byType(Scrollable).first;
  await tester.scrollUntilVisible(finder, 200, scrollable: scrollable);
  await tester.pumpAndSettle();

  // Pastikan widget benar-benar berada di area yang terlihat, bukan hanya
  // terbangun di tepi bawah viewport.
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  final bottomLimit = size.height - 150;
  final center = tester.getCenter(finder);
  if (center.dy > bottomLimit) {
    await tester.drag(
      find.byType(ListView).first,
      Offset(0, -(center.dy - bottomLimit + 80)),
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  // tester.pageBack() bergantung pada tooltip bahasa Inggris. Aplikasi kini
  // memakai locale Indonesia, jadi cari widget BackButton secara langsung.
  final finder = find.byType(BackButton).first;
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 800));
}

Future<void> fillLogin(
  WidgetTester tester, {
  required String email,
  required String password,
  required String submitText,
  required String expectedText,
}) async {
  final fields = find.byType(TextFormField);
  await waitForText(tester, fields.first);
  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), password);
  await tester.pumpAndSettle();

  final submit = find.text(submitText).first;
  await tester.ensureVisible(submit);
  await tester.pumpAndSettle();
  await tester.tap(submit);
  await tester.pump(const Duration(milliseconds: 500));
  await waitForText(
    tester,
    find.textContaining(expectedText),
    timeout: const Duration(seconds: 30),
  );
}

Future<void> selectRoleIfNeeded(WidgetTester tester, String roleCard) async {
  await waitForAnyText(
    tester,
    ['Pilih akses Anda', 'Selamat datang', 'Masuk ke panel'],
  );
  if (find.text('Pilih akses Anda').evaluate().isNotEmpty) {
    await tapText(tester, roleCard);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    // Pastikan setiap skenario mulai dari kondisi belum login.
    await SecureStorage.clearAll();
  });

  testWidgets('Alur karyawan: login, semua menu, profil, logout',
      (tester) async {
    await app.main();
    await selectRoleIfNeeded(tester, 'Masuk sebagai Karyawan');

    await fillLogin(
      tester,
      email: 'karyawan@company.com',
      password: 'karyawan123',
      submitText: 'Masuk',
      // Teks dengan koma hanya ada di header dashboard, bukan di form login.
      expectedText: 'Selamat datang,',
    );

    // Data divisi dari API harus tampil di header (bukan '-').
    expect(find.text('IT'), findsWidgets);

    await scrollTo(tester, 'Pengumuman');
    expect(find.text('Akses Cepat'), findsOneWidget);
    expect(find.text('Status Pengajuan'), findsOneWidget);
    expect(find.text('Buat Cuti'), findsOneWidget);

    await tapText(tester, 'Pengumuman');
    await waitForAnyText(tester, ['Informasi Terbaru', 'Belum ada pengumuman']);
    await back(tester);

    await scrollTo(tester, 'Izin/Sakit');
    await tapText(tester, 'Izin/Sakit');
    await waitForText(tester, find.text('Jenis Pengajuan'));
    await back(tester);

    await scrollTo(tester, 'Buat Cuti');
    await tapText(tester, 'Buat Cuti');
    await waitForText(tester, find.text('Periode Cuti'));
    expect(find.textContaining('Tanggal Mulai'), findsOneWidget);
    await back(tester);

    // Pusat pengajuan: tab cuti/izin dan filter status dapat dibuka.
    await tapLastText(tester, 'Pengajuan');
    await waitForText(tester, find.text('Ringkasan Pengajuan'));
    expect(find.text('Buat Pengajuan Cuti'), findsOneWidget);
    await tapText(tester, 'Izin/Sakit');
    await waitForText(tester, find.text('Buat Pengajuan Izin/Sakit'));
    expect(find.text('Disetujui'), findsWidgets);
    await tapText(tester, 'Buat Pengajuan Izin/Sakit');
    await waitForText(tester, find.text('Jenis Pengajuan'));
    await back(tester);
    await back(tester);

    // Navigasi bawah selalu terlihat.
    await tapLastText(tester, 'Riwayat');
    await waitForText(tester, find.text('Riwayat Absensi'));
    await tapText(tester, 'Terlambat');
    await tester.pumpAndSettle();
    await back(tester);

    await tapLastText(tester, 'Profil');
    await waitForText(tester, find.text('Informasi Akun'));
    expect(find.text('Divisi'), findsOneWidget);
    expect(find.text('Shift'), findsOneWidget);

    await scrollTo(tester, 'Keluar dari Akun');
    await tapText(tester, 'Keluar dari Akun');
    await tapText(tester, 'Keluar');
    await waitForAnyText(tester, [
      'Pilih akses Anda',
      'Selamat datang',
      'Masuk ke panel',
    ]);
  }, skip: appFlavor == 'admin');

  testWidgets('Alur admin: login, dashboard, semua menu, logout',
      (tester) async {
    await app.main();
    await selectRoleIfNeeded(tester, 'Masuk sebagai Admin');

    await fillLogin(
      tester,
      email: 'admin@company.com',
      password: 'admin123',
      submitText: 'Masuk sebagai Admin',
      expectedText: 'ADMIN PANEL',
    );

    await waitForText(tester, find.text('Karyawan Aktif'));
    expect(find.text('Kehadiran Hari Ini'), findsOneWidget);
    expect(find.text('Persetujuan Menunggu'), findsOneWidget);

    await scrollTo(tester, 'Monitor Absensi');
    await tapText(tester, 'Monitor Absensi');
    await waitForText(tester, find.text('Daftar Absensi'));
    await back(tester);

    // Buka persetujuan lewat navigasi bawah agar tidak ambigu dengan tile.
    await tapLastText(tester, 'Persetujuan');
    await waitForText(tester, find.text('Semua'));
    expect(find.text('Menunggu'), findsWidgets);
    await tapText(tester, 'Izin/Sakit');
    await tester.pump(const Duration(milliseconds: 800));
    await tapText(tester, 'Disetujui');
    await waitForText(
      tester,
      find.textContaining('Menampilkan riwayat pengajuan disetujui'),
    );
    await tapText(tester, 'Semua');
    await waitForText(
      tester,
      find.textContaining('Menampilkan riwayat pengajuan semua'),
    );
    await back(tester);

    await scrollTo(tester, 'Pengumuman');
    await tapText(tester, 'Pengumuman');
    await waitForAnyText(tester, ['Informasi Terbaru', 'Belum ada pengumuman']);
    await back(tester);

    await scrollTo(tester, 'Profil');
    await tapText(tester, 'Profil');
    await waitForText(tester, find.text('Informasi Akun'));
    expect(find.text('Divisi'), findsOneWidget);

    await scrollTo(tester, 'Keluar dari Akun');
    await tapText(tester, 'Keluar dari Akun');
    await tapText(tester, 'Keluar');
    await waitForAnyText(tester, [
      'Pilih akses Anda',
      'Selamat datang',
      'Masuk ke panel',
    ]);
  }, skip: appFlavor == 'employee');
}
