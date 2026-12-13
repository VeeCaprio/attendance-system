import 'package:attendance_mobile/core/constants/app_constants.dart';
import 'package:attendance_mobile/core/storage/secure_storage.dart';
import 'package:attendance_mobile/main.dart' as app;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// E2E ini sengaja tidak berjalan pada test biasa karena membuat data nyata.
/// Jalankan manual dengan:
/// flutter test integration_test/request_flow_test.dart \
///   -d emulator-5554 --flavor employee \
///   --dart-define=RUN_MUTATING_E2E=true
const _runMutatingE2e = bool.fromEnvironment('RUN_MUTATING_E2E');

Future<void> waitForText(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
    try {
      if (finder.evaluate().isNotEmpty) return;
    } on StateError {
      // Finder `.first`/`.last` melempar error saat belum ada elemen.
    }
  }
  fail('Tidak menemukan widget: $finder');
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await waitForText(tester, finder, timeout: const Duration(seconds: 10));
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> scrollTo(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  final scrollable = find.byType(Scrollable).first;
  await tester.scrollUntilVisible(finder, 200, scrollable: scrollable);
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  final finder = find.byType(BackButton).first;
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 800));
}

Future<void> fillLogin(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  final fields = find.byType(TextFormField);
  await waitForText(tester, fields);
  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), password);
  await tester.pumpAndSettle();

  final submit = find.text('Masuk').first;
  await tester.ensureVisible(submit);
  await tester.pumpAndSettle();
  await tester.tap(submit);
  await tester.pump(const Duration(milliseconds: 500));
  await waitForText(
    tester,
    find.textContaining('Selamat datang,'),
    timeout: const Duration(seconds: 30),
  );
}

Future<void> pilihTanggalHariIni(WidgetTester tester, Finder opener) async {
  await tester.tap(opener);
  await tester.pumpAndSettle();

  var ok = find.text('OKE');
  if (ok.evaluate().isEmpty) {
    ok = find.text('OK');
  }
  expect(ok, findsWidgets, reason: 'Tombol konfirmasi date picker tidak ada.');
  await tester.tap(ok.last);
  await tester.pumpAndSettle();
}

Future<void> kirimPengajuan(
  WidgetTester tester, {
  required String successMessage,
  required String reason,
}) async {
  final submit = find.text('Kirim Pengajuan').first;
  await tester.ensureVisible(submit);
  await tester.pumpAndSettle();
  await tester.tap(submit);
  await tester.pump(const Duration(milliseconds: 500));

  await waitForText(tester, find.text(successMessage));
  // Alasan harus muncul di riwayat setelah form berhasil dikirim.
  await waitForText(tester, find.text(reason));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _reviewViaAdminApi({
  required String leaveReason,
  required String permissionReason,
}) async {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  String? token;

  try {
    final login = await dio.post(
      AppConstants.login,
      data: {
        'email': 'admin@company.com',
        'password': 'admin123',
        'role': 'admin',
      },
    );
    token = login.data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw StateError('Token admin tidak diterima.');
    }
    dio.options.headers['Authorization'] = 'Bearer $token';

    final leaveResponse = await dio.get(
      AppConstants.adminLeaveRequests,
      queryParameters: {'status': 'pending'},
    );
    final leaves =
        (leaveResponse.data['data'] as List).cast<Map<String, dynamic>>();
    final leave = leaves.firstWhere(
      (item) => item['reason'] == leaveReason,
      orElse: () => throw StateError('Pengajuan cuti E2E tidak ditemukan.'),
    );
    await dio.patch(
      AppConstants.adminLeaveStatus(leave['id'] as int),
      data: {'status': 'approved'},
    );

    final permissionResponse = await dio.get(
      AppConstants.adminPermissionRequests,
      queryParameters: {'status': 'pending'},
    );
    final permissions =
        (permissionResponse.data['data'] as List).cast<Map<String, dynamic>>();
    final permission = permissions.firstWhere(
      (item) => item['reason'] == permissionReason,
      orElse: () => throw StateError('Pengajuan izin E2E tidak ditemukan.'),
    );
    await dio.patch(
      AppConstants.adminPermissionStatus(permission['id'] as int),
      data: {'status': 'rejected'},
    );
  } finally {
    if (token != null) {
      try {
        await dio.post(AppConstants.logout);
      } catch (_) {
        // Abaikan kegagalan logout saat cleanup test.
      }
    }
    dio.close();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await SecureStorage.clearAll();
  });

  testWidgets(
    'E2E pengajuan: submit cuti & izin, lalu lihat keputusan admin',
    (tester) async {
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final leaveReason = 'E2E CUTI $stamp';
      final permissionReason = 'E2E IZIN $stamp';

      await app.main();
      await fillLogin(
        tester,
        email: 'karyawan@company.com',
        password: 'karyawan123',
      );

      // Submit cuti melalui form yang sama dengan yang dipakai pengguna.
      await scrollTo(tester, 'Buat Cuti');
      await tapText(tester, 'Buat Cuti');
      await waitForText(tester, find.text('Periode Cuti'));

      await pilihTanggalHariIni(tester, find.text('Pilih tanggal').first);
      await pilihTanggalHariIni(tester, find.text('Pilih tanggal').first);
      await tester.enterText(find.byType(TextField).last, leaveReason);
      await kirimPengajuan(
        tester,
        successMessage: 'Pengajuan cuti berhasil dikirim.',
        reason: leaveReason,
      );
      await back(tester);

      // Submit izin/sakit melalui form yang sama dengan yang dipakai pengguna.
      await scrollTo(tester, 'Izin/Sakit');
      await tapText(tester, 'Izin/Sakit');
      await waitForText(tester, find.text('Jenis Pengajuan'));

      await tapText(tester, 'Sakit');
      await pilihTanggalHariIni(
        tester,
        find.text('Pilih tanggal pengajuan').first,
      );
      await tester.enterText(find.byType(TextField).last, permissionReason);
      await kirimPengajuan(
        tester,
        successMessage: 'Pengajuan berhasil dikirim.',
        reason: permissionReason,
      );
      await back(tester);

      // Proses keputusan admin lewat API agar status karyawan dapat diverifikasi
      // tanpa bergantung pada urutan dua flavor APK yang berbeda.
      await _reviewViaAdminApi(
        leaveReason: leaveReason,
        permissionReason: permissionReason,
      );

      // Cuti harus tampil disetujui.
      await tapText(tester, 'Pengajuan');
      await waitForText(tester, find.text('Ringkasan Pengajuan'));
      await waitForText(tester, find.text(leaveReason));
      await waitForText(tester, find.text('Disetujui'));

      await tester.tap(find.text(leaveReason).last);
      await tester.pump(const Duration(milliseconds: 500));
      await waitForText(tester, find.text('Pengajuan Disetujui'));
      await back(tester);

      // Izin/sakit harus tampil ditolak.
      await tapText(tester, 'Izin/Sakit');
      await waitForText(tester, find.text(permissionReason));
      await waitForText(tester, find.text('Ditolak'));

      await tester.tap(find.text(permissionReason).last);
      await tester.pump(const Duration(milliseconds: 500));
      await waitForText(tester, find.text('Pengajuan Ditolak'));

      // Logout agar sesi dan data lokal tidak tertinggal.
      await back(tester);
      await back(tester);
      await tapText(tester, 'Profil');
      await waitForText(tester, find.text('Informasi Akun'));
      await scrollTo(tester, 'Keluar dari Akun');
      await tapText(tester, 'Keluar dari Akun');
      await tapText(tester, 'Keluar');
      await waitForText(tester, find.text('Selamat datang'));
    },
    skip: appFlavor != 'employee' || !_runMutatingE2e,
  );
}
