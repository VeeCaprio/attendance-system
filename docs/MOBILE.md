# Panduan Operasional Sistem Absensi Mobile

Dokumen ini menjelaskan cara menjalankan, membangun, menguji, dan merawat
aplikasi absensi setelah alur pengajuan cuti/izin disambungkan end-to-end.

## Arsitektur

| Komponen | Teknologi | Lokasi | Port |
|---|---|---|---|
| Panel admin web | Laravel + Filament | `src/` | `80` / `443` |
| API mobile | FastAPI + SQLAlchemy | `mobile-api/` | `8000` |
| Aplikasi karyawan | Flutter flavor `employee` | `mobile/` | - |
| Aplikasi admin | Flutter flavor `admin` | `mobile/` | - |
| Database | MariaDB 10.11 | `db/data/` | `13306` (host) |

Data penting yang tidak boleh dihapus sembarangan:

- Database: `db/data/`
- Foto absensi: `src/storage/app/public/attendances/`
- Attendance lama `id=3` beserta fotonya harus tetap dipertahankan.

## 1. Menjalankan backend

Dari root repository:

```bash
docker compose up -d --build
docker compose ps
```

Pastikan semua container sehat:

```bash
curl http://localhost:8000/health
# {"status":"ok"}
```

Alamat yang dipakai:

- Panel web: `http://localhost` atau `http://<IP-LAN>` (misalnya
  `http://192.168.1.5`). Panel tidak terikat domain `.test`; CSS, JavaScript,
  dan foto mengikuti alamat yang sedang dibuka.
- Dokumentasi API: `http://localhost:8000/docs`
- API mobile dari host: `http://localhost:8000/api/mobile/v1`
- API mobile dari emulator Android: `http://10.0.2.2:8000/api/mobile/v1`
- API mobile dari HP fisik: ganti dengan IP LAN komputer, misalnya
  `http://192.168.1.5:8080/api/mobile/v1`

Jika container hilang setelah environment restart, jalankan lagi
`docker compose up -d`. Data tetap aman karena database dan foto memakai bind
mount.

## 1a. Menghubungkan HP fisik

### Opsi A — HP dan komputer satu Wi-Fi (disarankan)

1. Pastikan HP dan komputer terhubung ke jaringan Wi-Fi yang sama.
2. Cari IP LAN komputer:

   ```bash
   hostname -I
   # contoh: 192.168.1.5
   ```

3. Tes dari browser HP:

   ```text
   http://192.168.1.5:8080/health
   ```

   Hasil yang benar: `{"status":"ok"}`.

4. Build APK dengan alamat API tersebut:

   ```bash
   cd mobile
   ./tool/build_release.sh http://192.168.1.5:8080
   ```

5. Pasang APK ke HP:
   - Lewat USB debugging:

     ```bash
     adb devices
     adb install -r dist/app-employee-release.apk
     adb install -r dist/app-admin-release.apk
     ```

   - Atau kirim file APK dari folder `mobile/dist/` ke HP, lalu install
     secara manual. Aktifkan izin "Instal aplikasi tidak dikenal" untuk
     aplikasi file/Chrome yang dipakai.

Jika HP tidak bisa membuka alamat health, kemungkinan Wi-Fi memakai
**client isolation**, HP di jaringan berbeda, atau firewall komputer menutup
port `8000`. Gunakan Opsi B.

### Opsi B — Lewat kabel USB (adb reverse)

Cara ini tidak bergantung pada Wi-Fi dan cocok jika jaringan memblokir akses
antar-perangkat.

1. Aktifkan **Developer options** dan **USB debugging** di HP.
2. Hubungkan HP ke komputer dan setujui prompt debugging.
3. Pastikan HP terdeteksi:

   ```bash
   adb devices
   ```

4. Buat reverse port:

   ```bash
   adb reverse tcp:8000 tcp:8000
   ```

5. Build APK yang mengarah ke localhost HP:

   ```bash
   cd mobile
   ./tool/build_release.sh http://127.0.0.1:8000
   adb install -r dist/app-employee-release.apk
   adb install -r dist/app-admin-release.apk
   ```

6. Selama kabel terhubung dan `adb reverse` aktif, aplikasi dapat mengakses
   API komputer melalui `127.0.0.1:8000`.

### Setelah aplikasi terpasang

- Login karyawan: `karyawan@company.com` / `karyawan123`.
- Login admin: `admin@company.com` / `admin123`.
- Izinkan permission kamera dan lokasi saat check-in.
- Jika ganti IP komputer atau jaringan, build ulang APK dengan alamat baru.
  Alamat API tidak lagi di-hardcode di source code.

### Shift kerja

Sistem memakai tiga shift profesional:

| Shift | Jam | Toleransi telat |
|---|---|---|
| Pagi | 08:00 - 16:00 | 15 menit |
| Siang | 13:00 - 21:00 | 15 menit |
| Malam | 21:00 - 05:00 (+1 hari) | 15 menit |

- Setiap karyawan punya shift default yang diatur admin di panel.
- Saat check-in, karyawan dapat memilih shift lain bila jadwalnya berbeda.
- Setelah check-in, shift terkunci mengikuti data absensi agar riwayat konsisten.
- Shift malam dihitung melewati tengah malam dan check-out tetap dikenali
  hingga 16 jam setelah check-in.

### Lokasi kantor, GPS, dan foto absensi

Admin mengatur lokasi lewat panel web **Pengaturan → Lokasi Kantor**
(`/admin/manage-office-settings`). Isi nama/alamat kantor, koordinat latitude
dan longitude, radius absensi, serta batas akurasi GPS. Aktifkan opsi
**Wajibkan absensi di dalam area kantor** setelah koordinat dipastikan benar.

- Mock GPS selalu ditolak, meskipun validasi area sedang nonaktif.
- Saat validasi area aktif, absensi hanya diterima bila akurasi GPS memadai
  dan jarak ke kantor tidak melebihi radius + toleransi 30 meter.
- Bila koordinat belum diisi atau validasi belum diaktifkan, absensi tetap
  dapat dilakukan sebagai mode transisi.
- Foto check-in dan check-out wajib diambil langsung dari kamera. Pilihan
  galeri sudah dihapus agar bukti kehadiran tidak dapat dipalsukan.
- Backend menolak check-in tanpa foto dengan HTTP 422 dan memeriksa isi file
  (JPG/PNG/WebP), bukan hanya nama file.
- Foto check-in dan check-out disimpan terpisah. Detail absensi menampilkan
  koordinat, jarak, akurasi, serta kedua foto tersebut.
- Panel web sebaiknya dibuka dengan akun ber-role `super_admin`. Akun
  `admin@company.com` adalah akun untuk APK admin di HP.

### Rekap bulanan dan hari libur

Rekap menghitung hari kerja Senin-Jumat dikurangi tanggal pada tabel
**Hari Libur**. Alpha adalah hari kerja yang tidak tercakup absensi, cuti
disetujui, atau izin/sakit yang disetujui. Tanggal yang sama tidak dihitung
dua kali.

- Panel web: menu **Rekap Absensi** (`/admin/attendance-report`) dengan ekspor
  CSV dan PDF.
- APK admin: menu **Rekap Bulanan** pada dashboard admin.
- Hari libur dikelola di panel web melalui menu **Pengaturan → Hari Libur**.

### Keamanan akun

- Token login berlaku 30 hari. Nilai dapat diubah lewat environment
  `TOKEN_TTL_DAYS` pada container API.
- Menu **Profil → Ganti Password** mencabut sesi login di perangkat lain.
  Perangkat yang sedang dipakai tetap aktif agar pengguna tidak terlogout
  mendadak.
- Password baru minimal 8 karakter dan tidak boleh sama dengan password lama.

### Menjalankan server setelah laptop menyala

Aplikasi di HP tetap bisa dibuka tanpa Flutter, tetapi **server API harus
berjalan** di laptop agar login dan data absensi bisa dipakai.

Cara cepat:

1. Nyalakan laptop dan sambungkan ke Wi-Fi yang sama dengan HP.
2. Klik dua kali **Start Server Absensi** di Desktop.
3. Tunggu sampai muncul teks `Server SIAP dipakai.` beserta alamat IP.

Skrip tersebut menyalakan Docker, menjalankan container API/database/web, dan
mengecek kesehatan API. Alternatif lewat terminal:

```bash
cd /root/perkuliahan/attendance-system
tool/start_server.sh
```

Jika IP komputer berubah, skrip menampilkan peringatan. Build ulang APK:

```bash
cd mobile
./tool/build_release.sh http://IP-BARU:8080
```

Container memakai `restart: unless-stopped`, sehingga otomatis hidup lagi saat
Docker berjalan. Jangan biarkan laptop sleep saat aplikasi sedang dipakai.

Di WSL juga terpasang timer systemd `attendance-server.timer`. Timer ini
mengecek setiap 2 menit dan menyalakan kembali container yang mati atau hilang
setelah Docker Desktop/WSL restart. Jika Docker Desktop belum siap, timer
mencoba lagi pada putaran berikutnya.

### Tidak bisa login padahal password benar

Gejala ini hampir selalu berarti **server absensi sedang mati**, bukan akun
atau password yang salah. APK hanya menampilkan pesan koneksi gagal ketika API
tidak dapat dihubungi.

Cek dari terminal:

```bash
cd /root/perkuliahan/attendance-system
docker compose ps
curl http://127.0.0.1:8000/health
```

Jika container tidak muncul atau health gagal, nyalakan dengan:

```bash
tool/start_server.sh
```

Timer `attendance-server.timer` akan mencoba memulihkan otomatis. Untuk melihat
statusnya:

```bash
systemctl list-timers attendance-server.timer
systemctl status attendance-server.service
```

Saat login Windows, folder Startup juga menjalankan `tool/start_server.sh`
secara otomatis. Jika autostart perlu dipasang ulang setelah environment
di-reset, jalankan:

```bash
tool/install_autostart.sh
```

### Panel web tampil tanpa warna atau tombol login tidak merespons

Penyebabnya adalah aset panel yang dipaksa memakai domain `.test`. Sekarang
`APP_URL` dan `ASSET_URL` di `.env` tidak lagi menunjuk domain tersebut. Jangan
mengubah `ASSET_URL` menjadi `https://attendancesystem.test`, karena HP tidak
bisa membuka domain itu.

Uji cepat dari terminal:

```bash
curl -s http://127.0.0.1/admin/login | grep -o 'http://127.0.0.1/css' | head -1
```

Jika output kosong, pastikan container PHP memakai image terbaru:

```bash
docker compose up -d --build php nginx
```

## 2. Akun demo

| Role | Email | Password |
|---|---|---|
| Karyawan | `karyawan@company.com` | `karyawan123` |
| Admin | `admin@company.com` | `admin123` |

Akun ini hanya untuk pengembangan/demo. Ganti password sebelum dipakai di
lingkungan nyata.

## 3. Build dan install APK

Untuk emulator (API `10.0.2.2`):

```bash
cd mobile
flutter pub get
flutter build apk --release --flavor employee
flutter build apk --release --flavor admin
```

Untuk HP fisik, gunakan IP LAN komputer:

```bash
cd mobile
./tool/build_release.sh http://192.168.1.5:8080
```

Script akan menghasilkan APK di folder `mobile/dist/`:

- `dist/app-employee-release.apk`
- `dist/app-admin-release.apk`

Script juga menyalin APK ke `src/public/downloads/` agar bisa diunduh
langsung dari HP (memakai port 8081 — pintu web dari luar WSL lewat portproxy
Windows, sama seperti 8080 untuk API):

```text
http://IP-KOMPUTER:8081/downloads/app-employee-release.apk
http://IP-KOMPUTER:8081/downloads/app-admin-release.apk
```

Alamat API yang tertanam dicatat di `mobile/dist/api_base_url.txt` dan dipakai
oleh `tool/start_server.sh` untuk mendeteksi perubahan IP.

Build manual tanpa script juga bisa:

```bash
flutter build apk --release --flavor employee \
  --dart-define=API_BASE_URL=http://192.168.1.5:8080
flutter build apk --release --flavor admin \
  --dart-define=API_BASE_URL=http://192.168.1.5:8080
```

Hasil build manual tetap berada di `build/app/outputs/flutter-apk/`.

Install ke emulator/HP yang terhubung:

```bash
adb install -r build/app/outputs/flutter-apk/app-employee-release.apk
adb install -r build/app/outputs/flutter-apk/app-admin-release.apk
```

Saat ini release masih ditandatangani dengan debug key. Untuk distribusi,
buat keystore release dan ganti `signingConfig` di
`android/app/build.gradle`.

## 4. Testing

### Unit test dan analisis statis

```bash
cd mobile
flutter analyze
flutter test
```

### Integration test non-mutasi

Test ini hanya login, membuka menu, dan logout. Tidak membuat pengajuan baru.

```bash
cd mobile
flutter test integration_test/app_test.dart -d emulator-5554 --flavor employee
flutter test integration_test/app_test.dart -d emulator-5554 --flavor admin
```

### Integration test submit pengajuan (membuat data)

Test ini benar-benar submit cuti dan izin/sakit, lalu memproses keputusan admin
lewat API dan memverifikasi status di aplikasi karyawan.

```bash
cd mobile
flutter test integration_test/request_flow_test.dart \
  -d emulator-5554 \
  --flavor employee \
  --dart-define=RUN_MUTATING_E2E=true
```

Setelah test selesai, hapus data ujinya:

```bash
mobile/tool/cleanup_e2e_requests.sh
```

Test ini sengaja tidak berjalan pada test biasa karena membuat data nyata.

### Uji negatif API

Skrip ini menguji validasi tanggal, payload ISO lama, akses role, filter status,
dan proteksi double review. Data uji dibersihkan otomatis.

```bash
cd /root/perkuliahan/attendance-system
python3 mobile-api/tests/api_negative_test.py
```

Total skenario saat ini: 41. Hasil yang diharapkan: semua `PASS`.

### Uji kontrak shift API

Skrip ini memastikan tiga shift tersedia beserta jam dan toleransinya, serta
objek shift ikut pada riwayat, absensi hari ini, dan monitor admin.

```bash
cd /root/perkuliahan/attendance-system
python3 mobile-api/tests/api_shift_test.py
```

Total skenario saat ini: 22. Hasil yang diharapkan: semua `PASS`.

### Uji fitur profesional API

Skrip ini menguji pengaturan kantor, geofence, penolakan mock GPS, rekap
bulanan, dan validasi ganti password. Pengaturan geofence sementara
dikembalikan otomatis di blok `finally`.

```bash
cd /root/perkuliahan/attendance-system
python3 mobile-api/tests/api_professional_test.py
```

Total skenario saat ini: 13. Hasil yang diharapkan: semua `PASS`.

## 5. Alur manual yang wajib dicek sebelum demo

1. Login karyawan.
2. Buat cuti dengan tanggal valid, pastikan muncul snackbar sukses dan status
   Menunggu.
3. Buat izin/sakit, pastikan muncul snackbar sukses dan status Menunggu.
4. Login admin, buka menu Persetujuan.
5. Setujui cuti dan tolak izin.
6. Login kembali sebagai karyawan, buka Pusat Pengajuan, dan pastikan status
   serta riwayat sudah berubah.
7. Buka detail pengajuan dan pastikan waktu proses tampil.
8. Cek Riwayat Absensi dan pastikan filter status berjalan.
9. Cek attendance lama `id=3` beserta fotonya masih bisa diakses.
10. Buka Check-In, pastikan tiga shift (Pagi, Siang, Malam) tampil, pilih satu,
    lalu pastikan shift terkunci saat check-out.
11. Buka detail absensi dan pastikan nama shift beserta jamnya tampil.
12. Atur lokasi kantor di panel web, aktifkan validasi area, lalu pastikan
    absensi dari luar radius dan mock GPS ditolak dengan pesan yang jelas.
13. Pastikan foto hanya bisa diambil dari kamera dan foto check-out tampil
    terpisah pada detail absensi.
14. Buka Rekap Bulanan di APK admin dan Laporan Absensi di panel web; cek
    angka hari kerja, alpha, serta ekspor CSV/PDF.
15. Tambahkan satu hari libur, pastikan hari kerja pada rekap berkurang.
16. Ganti password dari Profil, login ulang dengan password baru, lalu
    kembalikan password demo.

## 6. Troubleshooting

### `422 Tanggal mulai tidak valid`

Penyebab lama: aplikasi mengirim ISO datetime lengkap, sedangkan backend hanya
menerima tanggal. Perbaikan saat ini:

- Client mengirim `yyyy-MM-dd` lewat `Formatters.apiDate()`.
- Backend tetap menerima ISO datetime lama untuk kompatibilitas APK lama.

Jika muncul lagi, cek payload di log API dan pastikan format tanggal yang
dikirim.

### `401` atau `403`

- `401`: token tidak ada/kedaluwarsa. Login ulang.
- `403`: akun karyawan mencoba endpoint admin, atau role akun tidak sesuai.

### Emulator tidak bisa menghubungi API

Pastikan aplikasi memakai `10.0.2.2`, bukan `localhost`. `localhost` di
emulator menunjuk ke emulator itu sendiri.

```bash
adb shell curl -s http://10.0.2.2:8000/health
```

### Port API kenapa memakai 8080 untuk akses luar

Pada WSL mode `mirrored`, Windows host tidak bisa mengakses IP LAN-nya sendiri
pada port docker (8000/80) — port tersebut hanya dilayani untuk `localhost`.
Karena itu akses dari luar WSL (Windows, emulator Android, HP fisik) memakai
**port 8080** lewat portproxy Windows:

```bash
netsh interface portproxy show all
# 0.0.0.0:8080  ->  127.0.0.1:8000
```

Konfigurasi portproxy tersimpan di registry Windows dan aktif otomatis bersama
layanan IP Helper. Firewall Windows sudah dibuka untuk port 8080 (rule
`AttendanceAPI-8080`), dan container API juga mempublish `8080:8000`.

- Dari Windows: `http://<IP>:8080/health`
- Dari HP fisik / emulator: `http://<IP>:8080/health` (satu Wi-Fi dengan server)
- Dari WSL: `http://localhost:8000/health`

Jika HP tidak bisa terhubung setelah restart Windows, periksa ulang portproxy
(`netsh interface portproxy show all`) dan firewall Windows. Pastikan juga HP
dan laptop berada di Wi-Fi yang sama dan router tidak mengaktifkan isolasi
antar-perangkat.

### APK release tertutup saat izin kamera diberikan

Gejala: setelah memilih **While using the app**, aplikasi langsung hilang atau
kembali ke home.

Penyebab: plugin `integration_test` ikut masuk runtime release dan membawa
`net.sf.kxml:kxml2`. Saat R8 mengecilkan APK, interface `XmlPullParser` milik
`kxml2` ikut di-obfuscate; `FileProvider` memanggil parser platform yang tidak
mengimplementasikan interface tersebut sehingga muncul
`IncompatibleClassChangeError`.

Perbaikan ada di `mobile/android/app/build.gradle`: `kxml2` dikecualikan dari
`*ReleaseRuntimeClasspath`. Jangan hapus blok tersebut. Setelah mengubah
dependensi plugin, build ulang APK release dan pastikan kamera tetap terbuka
saat izin diberikan pertama kali.

### Panel web error `Vite manifest not found`

Panel memakai tema Vite. Folder `src/public/build/` tidak disimpan di Git,
jadi aset perlu dibangun sekali setelah clone atau setelah memperbarui
tampilan:

```bash
cd src
npm ci --no-audit --no-fund
npm run build
```

`tool/start_server.sh` melakukan langkah ini otomatis bila manifest belum ada
dan `npm` tersedia.

### Container API/DB tidak berjalan

```bash
docker compose ps
docker compose up -d
docker logs --tail 100 attendance-system_api
```

### Build APK warning `compileSdk 35`

Plugin `flutter_plugin_android_lifecycle` meminta compileSdk 35. Build masih
berhasil dengan compileSdk 34, tetapi sebaiknya dinaikkan ke 35 saat akan
merilis versi final.

## 7. Backup dan restore

Backup database dan foto sebelum perubahan besar:

```bash
BACKUP_DIR="/root/perkuliahan/attendance-system-backups/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

docker exec attendance-system_db sh -c \
  'exec mysqldump -uroot -pp455w0rd --single-transaction --quick attendancesystem' \
  > "$BACKUP_DIR/attendancesystem.sql"

tar -czf "$BACKUP_DIR/storage-public.tar.gz" \
  -C src/storage/app/public .
```

Restore database:

```bash
docker exec -i attendance-system_db mysql -uroot -pp455w0rd attendancesystem \
  < "$BACKUP_DIR/attendancesystem.sql"
```

## 8. Checklist sebelum demo

- [ ] `docker compose ps` menunjukkan semua container `Up`.
- [ ] `curl http://localhost:8000/health` mengembalikan `{"status":"ok"}`.
- [ ] APK employee dan admin release sudah terpasang.
- [ ] Akun karyawan dan admin bisa login.
- [ ] Submit cuti dan izin/sakit berhasil.
- [ ] Approval dan reject admin berhasil.
- [ ] Status dan riwayat berubah di aplikasi karyawan.
- [ ] Attendance `id=3` dan fotonya masih ada.
- [ ] Lokasi kantor dan radius sudah diatur; mock GPS serta lokasi luar area
      ditolak.
- [ ] Foto absensi hanya bisa dari kamera; foto check-in/check-out terpisah.
- [ ] Rekap bulanan dan ekspor CSV/PDF panel web berjalan.
- [ ] Hari libur mengurangi jumlah hari kerja pada rekap.
- [ ] Ganti password berhasil dan sesi perangkat lain keluar.
- [ ] Data uji `E2E ...` sudah dibersihkan.
- [ ] `flutter analyze`, `flutter test`, dan integration test lulus.
