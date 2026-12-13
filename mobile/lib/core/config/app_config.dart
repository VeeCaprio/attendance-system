import 'package:flutter/services.dart';

/// Konfigurasi aplikasi berdasarkan flavor Android.
///
/// - `employee` -> Absensi Karyawan
/// - `admin`    -> Absensi Admin
/// - tanpa flavor -> aplikasi lama dengan pemilihan role (kompatibel).
class AppConfig {
  AppConfig._();

  static const String _dartRole =
      String.fromEnvironment('APP_ROLE', defaultValue: '');

  static String get flavor {
    const runtimeFlavor = appFlavor;
    if (runtimeFlavor == 'employee' || runtimeFlavor == 'admin') {
      return runtimeFlavor!;
    }
    if (_dartRole == 'employee' || _dartRole == 'admin') {
      return _dartRole;
    }
    return '';
  }

  static bool get hasRole => flavor.isNotEmpty;
  static bool get isAdmin => flavor == 'admin';

  static String get appName {
    if (!hasRole) return 'AttendanceSys';
    return isAdmin ? 'Absensi Admin' : 'Absensi Karyawan';
  }

  static String get loginRoute =>
      isAdmin ? '/admin-login' : '/karyawan-login';

  static String get logoutRoute => hasRole ? loginRoute : '/role-selection';
}
