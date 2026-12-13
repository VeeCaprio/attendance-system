# Absensi Mobile

Aplikasi Flutter untuk karyawan dan admin. Kedua APK memakai satu codebase
dengan flavor terpisah:

- `employee` → `app-employee-release.apk`
- `admin` → `app-admin-release.apk`

Panduan lengkap menjalankan backend, build APK, testing, backup, dan
troubleshooting ada di [`../docs/MOBILE.md`](../docs/MOBILE.md).

## Quick start

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --flavor employee
flutter build apk --release --flavor admin
```

Install APK:

```bash
adb install -r build/app/outputs/flutter-apk/app-employee-release.apk
adb install -r build/app/outputs/flutter-apk/app-admin-release.apk
```

API default untuk emulator: `http://10.0.2.2:8000`.

## HP fisik

Build APK dengan IP LAN komputer:

```bash
./tool/build_release.sh http://192.168.1.6:8000
adb install -r dist/app-employee-release.apk
adb install -r dist/app-admin-release.apk
```

Jika HP dan komputer tidak bisa terhubung lewat Wi-Fi, gunakan `adb reverse`:

```bash
adb reverse tcp:8000 tcp:8000
./tool/build_release.sh http://127.0.0.1:8000
adb install -r dist/app-employee-release.apk
adb install -r dist/app-admin-release.apk
```

Detail lengkap ada di [`../docs/MOBILE.md`](../docs/MOBILE.md).
