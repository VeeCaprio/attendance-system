import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:attendance_mobile/core/config/app_config.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/data/models/employee_model.dart';
import 'package:attendance_mobile/data/models/office_model.dart';
import 'package:attendance_mobile/data/models/shift_model.dart';
import 'package:attendance_mobile/providers/attendance_provider.dart';
import 'package:attendance_mobile/providers/auth_provider.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';
import 'package:fluttertoast/fluttertoast.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  File? _photoFile;
  Position? _currentPosition;
  bool _isGettingLocation = false;
  bool _initializing = true;
  bool _mockDetected = false;
  int? _selectedShiftId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadToday());
  }

  Future<void> _loadToday() async {
    try {
      await context.read<AttendanceProvider>().loadAttendances();
      if (!mounted) return;
      final attendance = context.read<AttendanceProvider>();
      final employee = context.read<AuthProvider>().employee;
      final today = attendance.todayAttendance;
      final activeShift = today == null
          ? null
          : attendance.shiftById(today.shiftId) ?? today.shift;
      setState(() {
        _selectedShiftId =
            activeShift?.id ?? attendance.defaultShiftFor(employee)?.id;
      });
    } finally {
      if (mounted) setState(() => _initializing = false);
    }
  }

  Future<void> _getLocation() async {
    if (_isGettingLocation) return;
    final office = context.read<AttendanceProvider>().office;
    setState(() => _isGettingLocation = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showToast(
          'Layanan lokasi tidak aktif. Aktifkan GPS lalu coba lagi.',
          Colors.orange,
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showToast('Izin lokasi ditolak.', Colors.red);
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showToast(
          'Izin lokasi ditolak permanen. Aktifkan melalui Pengaturan aplikasi.',
          Colors.red,
        );
        await Geolocator.openAppSettings();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 20),
      );

      if (position.isMocked) {
        if (mounted) {
          setState(() {
            _currentPosition = null;
            _mockDetected = true;
          });
        }
        _showToast(
          'Mock GPS terdeteksi. Matikan aplikasi lokasi palsu lalu coba lagi.',
          Colors.red,
        );
        return;
      }

      if (mounted) {
        setState(() {
          _currentPosition = position;
          _mockDetected = false;
        });
      }

      if (office.enforceGeofence &&
          office.maxAccuracyMeters > 0 &&
          position.accuracy > office.maxAccuracyMeters) {
        _showToast(
          'Akurasi GPS masih ${position.accuracy.toStringAsFixed(0)} m. '
          'Tunggu sinyal membaik sebelum absen.',
          Colors.orange,
        );
      }
    } catch (e) {
      debugPrint('GET LOCATION ERROR: $e');
      _showToast(
        'Gagal mendapatkan lokasi. Pastikan GPS aktif lalu coba lagi.',
        Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _isGettingLocation = false);
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() => _photoFile = File(picked.path));
      }
    } catch (e) {
      debugPrint('PICK IMAGE ERROR: $e');
      _showToast('Gagal mengambil foto. Periksa izin kamera.', Colors.red);
    }
  }

  Future<void> _handleSubmit(int? shiftId) async {
    final attendance = context.read<AttendanceProvider>();
    final today = attendance.todayAttendance;

    if (today != null && today.checkOut != null) {
      _showToast('Absensi hari ini sudah selesai.', Colors.orange);
      return;
    }

    final isCheckOut =
        today != null && today.checkIn != null && today.checkOut == null;

    if (isCheckOut && today.id <= 0) {
      _showToast(
        'Data absensi hari ini tidak valid. Muat ulang dashboard.',
        Colors.orange,
      );
      return;
    }

    if (_currentPosition == null) {
      _showToast('Lokasi belum didapatkan.', Colors.orange);
      return;
    }
    if (_currentPosition!.isMocked || _mockDetected) {
      _showToast(
        'Mock GPS terdeteksi. Matikan lokasi palsu lalu ambil lokasi ulang.',
        Colors.red,
      );
      return;
    }
    if (_photoFile == null) {
      _showToast('Foto wajib diambil langsung dari kamera.', Colors.orange);
      return;
    }

    final office = attendance.office;
    if (office.enforceGeofence && office.hasCoordinate) {
      final distance = _distanceToOffice(office);
      if (distance != null && distance > office.radiusMeters + 30) {
        _showToast(
          'Anda berada ${distance.toStringAsFixed(0)} m dari kantor. '
          'Maksimal ${office.radiusMeters} m.',
          Colors.red,
        );
        return;
      }
      if (office.maxAccuracyMeters > 0 &&
          _currentPosition!.accuracy > office.maxAccuracyMeters) {
        _showToast(
          'Akurasi GPS terlalu rendah. Tunggu sinyal membaik lalu coba lagi.',
          Colors.red,
        );
        return;
      }
    }

    final success = isCheckOut
        ? await attendance.checkOut(
            attendanceId: today.id,
            latitude: _currentPosition!.latitude,
            longitude: _currentPosition!.longitude,
            accuracy: _currentPosition!.accuracy,
            isMocked: _currentPosition!.isMocked,
            photoPath: _photoFile!.path,
          )
        : await attendance.checkIn(
            status: 'hadir',
            latitude: _currentPosition!.latitude,
            longitude: _currentPosition!.longitude,
            accuracy: _currentPosition!.accuracy,
            isMocked: _currentPosition!.isMocked,
            photoPath: _photoFile!.path,
            shiftId: shiftId,
          );

    if (!mounted) return;

    if (success) {
      _showToast(
        isCheckOut ? 'Check-out berhasil' : 'Check-in berhasil',
        Colors.green,
      );
      Navigator.of(context).pushReplacementNamed(
        AppConfig.isAdmin ? AppRoutes.adminDashboard : AppRoutes.dashboard,
      );
    } else {
      _showToast(
        attendance.error ?? (isCheckOut ? 'Check-out gagal' : 'Check-in gagal'),
        Colors.red,
      );
    }
  }

  void _showToast(String message, Color color) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: color,
      textColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    final attendance = context.watch<AttendanceProvider>();
    final employee = context.watch<AuthProvider>().employee;
    final today = attendance.todayAttendance;
    final isCheckOut =
        today != null && today.checkIn != null && today.checkOut == null;
    final isCompleted = today != null && today.checkOut != null;
    final selectedShift = _resolveShift(attendance, employee, today);
    final office = attendance.office;
    final distance = _distanceToOffice(office);
    final outsideArea = office.enforceGeofence &&
        office.hasCoordinate &&
        distance != null &&
        distance > office.radiusMeters + 30;
    final lowAccuracy = office.enforceGeofence &&
        office.maxAccuracyMeters > 0 &&
        _currentPosition != null &&
        _currentPosition!.accuracy > office.maxAccuracyMeters;

    if (_initializing) {
      return Scaffold(
        appBar: AppBar(title: const Text('Absensi')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isCheckOut ? 'Check-Out' : 'Check-In'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          _heroCard(isCheckOut, isCompleted, today, selectedShift),
          const SizedBox(height: 16),
          _shiftCard(
            attendance,
            employee,
            selectedShift,
            locked: today != null,
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _iconBox(
                      Icons.gps_fixed_rounded,
                      _currentPosition != null
                          ? AppColors.green
                          : AppColors.amber,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Lokasi & Area Kantor',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _currentPosition != null
                                ? '${_currentPosition!.latitude.toStringAsFixed(6)}, '
                                    '${_currentPosition!.longitude.toStringAsFixed(6)} '
                                    '• akurasi ${_currentPosition!.accuracy.toStringAsFixed(0)} m'
                                : 'Lokasi belum didapatkan',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: _currentPosition != null
                                  ? AppColors.textMuted
                                  : AppColors.amber,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_currentPosition != null)
                      const StatusPill(
                        label: 'Aktif',
                        color: AppColors.green,
                        icon: Icons.check_circle_rounded,
                      )
                    else if (_mockDetected)
                      const StatusPill(
                        label: 'Mock GPS',
                        color: AppColors.red,
                        icon: Icons.warning_amber_rounded,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _locationLine(
                        Icons.business_rounded,
                        office.name,
                        color: AppColors.primary,
                      ),
                      if (office.address != null && office.address!.isNotEmpty)
                        _locationLine(
                          Icons.place_outlined,
                          office.address!,
                          color: AppColors.textMuted,
                        ),
                      if (office.hasCoordinate)
                        _locationLine(
                          Icons.radio_button_checked_rounded,
                          'Radius ${office.radiusMeters} m • '
                              '${office.enforceGeofence ? 'validasi area aktif' : 'validasi area belum aktif'}',
                          color: office.enforceGeofence
                              ? AppColors.green
                              : AppColors.textMuted,
                        )
                      else
                        _locationLine(
                          Icons.info_outline_rounded,
                          'Admin belum mengatur titik koordinat kantor.',
                          color: AppColors.amber,
                        ),
                      if (distance != null)
                        _locationLine(
                          Icons.near_me_rounded,
                          'Jarak ke kantor ${distance.toStringAsFixed(0)} m',
                          color: outsideArea ? AppColors.red : AppColors.green,
                        ),
                    ],
                  ),
                ),
                if (_mockDetected) ...[
                  const SizedBox(height: 10),
                  _warningText(
                    'Mock GPS terdeteksi. Matikan aplikasi lokasi palsu, '
                    'lalu tekan Perbarui Lokasi.',
                  ),
                ],
                if (distance != null && outsideArea) ...[
                  const SizedBox(height: 10),
                  _warningText(
                    'Anda berada ${distance.toStringAsFixed(0)} m dari kantor. '
                    'Absensi hanya diizinkan dalam radius ${office.radiusMeters} m.',
                  ),
                ],
                if (lowAccuracy) ...[
                  const SizedBox(height: 10),
                  _warningText(
                    'Akurasi GPS ${_currentPosition!.accuracy.toStringAsFixed(0)} m '
                    'melebihi batas ${office.maxAccuracyMeters} m. Tunggu sinyal membaik.',
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isGettingLocation ? null : _getLocation,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                      backgroundColor: Colors.white,
                    ),
                    icon: _isGettingLocation
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location_rounded, size: 18),
                    label: Text(
                      _isGettingLocation
                          ? 'Mendapatkan lokasi...'
                          : _currentPosition != null
                              ? 'Perbarui Lokasi'
                              : 'Dapatkan Lokasi',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _iconBox(Icons.camera_alt_rounded, AppColors.primary),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Foto Absensi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Ambil foto langsung dari kamera. Galeri tidak diizinkan.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: isCompleted ? null : _pickImage,
                  child: Container(
                    height: 210,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _photoFile != null
                            ? AppColors.primary.withOpacity(0.4)
                            : AppColors.border,
                        width: _photoFile != null ? 1.5 : 1,
                      ),
                    ),
                    child: _photoFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.file(_photoFile!, fit: BoxFit.cover),
                                Positioned(
                                  right: 10,
                                  bottom: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.navy.withOpacity(0.75),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.refresh_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          'Ganti foto',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 26,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Tap untuk ambil foto',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Kamera wajib • tanpa galeri',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (isCompleted)
            AppCard(
              color: AppColors.greenSoft,
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: AppColors.green,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Absensi hari ini sudah selesai. Check-out pukul ${Formatters.time(today.checkOut)}.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.green,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: attendance.isLoading
                    ? null
                    : () => _handleSubmit(selectedShift?.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCheckOut ? AppColors.red : AppColors.green,
                  minimumSize: const Size(0, 54),
                ),
                icon: attendance.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        isCheckOut
                            ? Icons.logout_rounded
                            : Icons.fingerprint_rounded,
                      ),
                label: Text(
                  isCheckOut ? 'Check-Out Sekarang' : 'Check-In Sekarang',
                ),
              ),
            ),
          const SizedBox(height: 10),
          const Text(
            'Pastikan GPS aktif, Anda berada di area kantor, dan foto diambil langsung dari kamera.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  ShiftModel? _resolveShift(
    AttendanceProvider attendance,
    EmployeeModel? employee,
    AttendanceModel? today,
  ) {
    if (today != null) {
      final active = attendance.shiftById(today.shiftId) ?? today.shift;
      if (active != null) return active;
    }
    return attendance.shiftById(_selectedShiftId) ??
        attendance.defaultShiftFor(employee);
  }

  Widget _shiftCard(
    AttendanceProvider attendance,
    EmployeeModel? employee,
    ShiftModel? selected, {
    required bool locked,
  }) {
    final defaultShift = attendance.defaultShiftFor(employee);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBox(
                locked ? Icons.lock_clock_rounded : Icons.badge_outlined,
                locked ? AppColors.green : AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Shift Kerja',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      locked
                          ? 'Shift terkunci karena absensi hari ini sudah dimulai.'
                          : 'Pilih shift sesuai jadwal. Shift default Anda ditandai.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (attendance.shifts.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Daftar shift belum tersedia. Muat ulang halaman beranda untuk mencoba lagi.',
                style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
              ),
            )
          else
            ...attendance.shifts.map(
              (shift) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _shiftOption(
                  shift: shift,
                  selected: selected?.id == shift.id,
                  isDefault: defaultShift?.id == shift.id,
                  locked: locked,
                  onTap: () => setState(() => _selectedShiftId = shift.id),
                ),
              ),
            ),
          if (locked && selected != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Absensi tercatat pada ${selected.name} (${selected.displayRange}).',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _shiftOption({
    required ShiftModel shift,
    required bool selected,
    required bool isDefault,
    required bool locked,
    required VoidCallback onTap,
  }) {
    final color = _shiftColor(shift);
    return InkWell(
      onTap: locked ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.08) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color.withOpacity(0.7) : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(_shiftIcon(shift), size: 19, color: color),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        shift.shortName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (isDefault) _miniBadge('Default', AppColors.primary),
                      if (shift.isOvernight)
                        _miniBadge('+1 hari', const Color(0xFF6D28D9)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${shift.startLabel} - ${shift.endLabel}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              locked
                  ? Icons.lock_rounded
                  : selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
              size: 21,
              color: locked
                  ? AppColors.textMuted
                  : selected
                      ? color
                      : AppColors.textMuted.withOpacity(0.65),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Color _shiftColor(ShiftModel shift) {
    switch (shift.shortName.toLowerCase()) {
      case 'pagi':
        return const Color(0xFFF59E0B);
      case 'siang':
        return const Color(0xFF2563EB);
      case 'malam':
        return const Color(0xFF6D28D9);
      default:
        return AppColors.primary;
    }
  }

  IconData _shiftIcon(ShiftModel shift) {
    switch (shift.shortName.toLowerCase()) {
      case 'pagi':
        return Icons.wb_twilight_rounded;
      case 'siang':
        return Icons.wb_sunny_rounded;
      case 'malam':
        return Icons.nightlight_round;
      default:
        return Icons.schedule_rounded;
    }
  }

  Widget _heroCard(
    bool isCheckOut,
    bool isCompleted,
    AttendanceModel? today,
    ShiftModel? shift,
  ) {
    final colors = isCheckOut
        ? const [Color(0xFF7F1D1D), Color(0xFFDC2626)]
        : isCompleted
            ? const [Color(0xFF14532D), Color(0xFF16A34A)]
            : const [Color(0xFF172554), Color(0xFF1D4ED8), Color(0xFF2563EB)];
    final title = isCompleted
        ? 'Absensi Selesai'
        : isCheckOut
            ? 'Absensi Keluar'
            : 'Absensi Masuk';
    final subtitle = isCompleted
        ? 'Terima kasih, pekerjaan hari ini tercatat dengan baik.'
        : isCheckOut
            ? 'Pastikan pekerjaan Anda sudah selesai sebelum check-out.'
            : 'Pastikan Anda berada di lokasi kantor saat melakukan absensi.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.last.withOpacity(0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isCompleted
                      ? Icons.verified_rounded
                      : isCheckOut
                          ? Icons.logout_rounded
                          : Icons.fingerprint_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: Colors.white.withOpacity(0.75),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _heroChip(
                    Icons.calendar_today_rounded,
                    DateFormat('EEEE, dd MMM yyyy', 'id_ID')
                        .format(DateTime.now()),
                  ),
                  if (shift != null)
                    _heroChip(
                      Icons.schedule_rounded,
                      '${shift.shortName} • ${shift.rangeLabel}',
                    ),
                  if (isCheckOut || isCompleted)
                    _heroChip(
                      Icons.login_rounded,
                      'Masuk ${Formatters.time(today?.checkIn)}',
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white.withOpacity(0.85)),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }

  double? _distanceToOffice(OfficeModel office) {
    if (!office.hasCoordinate || _currentPosition == null) return null;
    return Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      office.latitude!,
      office.longitude!,
    );
  }

  Widget _locationLine(IconData icon, String text, {required Color color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _warningText(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.redSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.red.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 16,
            color: AppColors.red,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 10.5,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: AppColors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
