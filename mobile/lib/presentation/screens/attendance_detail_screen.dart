import 'package:flutter/material.dart';
import 'package:attendance_mobile/core/constants/app_constants.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/data/repositories/attendance_repository.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class AttendanceDetailScreen extends StatefulWidget {
  final int attendanceId;
  const AttendanceDetailScreen({super.key, required this.attendanceId});

  @override
  State<AttendanceDetailScreen> createState() => _AttendanceDetailScreenState();
}

class _AttendanceDetailScreenState extends State<AttendanceDetailScreen> {
  final AttendanceRepository _repository = AttendanceRepository();
  AttendanceModel? _attendance;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final attendance =
          await _repository.getAttendanceDetail(widget.attendanceId);
      if (mounted) {
        setState(() {
          _attendance = attendance;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Absensi')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErrorState(message: _error!, onRetry: _loadDetail)
              : _attendance == null
                  ? const EmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'Data tidak ditemukan',
                      message: 'Data absensi yang Anda cari tidak tersedia.',
                    )
                  : _detailBody(_attendance!),
    );
  }

  Widget _detailBody(AttendanceModel attendance) {
    final isPresent = attendance.status == 'hadir';
    final accent = isPresent ? AppColors.green : AppColors.amber;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isPresent
                  ? const [Color(0xFF14532D), Color(0xFF16A34A)]
                  : const [Color(0xFF78350F), Color(0xFFF59E0B)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isPresent
                          ? Icons.check_circle_rounded
                          : Icons.schedule_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPresent ? 'Hadir' : attendance.status.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.date(
                            attendance.date,
                            pattern: 'EEEE, dd MMMM yyyy',
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (attendance.isLate)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'TERLAMBAT',
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 0.6,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _timeBox(
                      'Masuk',
                      Formatters.time(attendance.checkIn),
                      Icons.login_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _timeBox(
                      'Keluar',
                      Formatters.time(attendance.checkOut),
                      Icons.logout_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle(title: 'Rincian Absensi'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              InfoRow(
                icon: Icons.work_outline_rounded,
                label: 'Shift',
                value: attendance.shiftName ?? '-',
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.schedule_rounded,
                label: 'Jam Shift',
                value: attendance.shift == null
                    ? '-'
                    : attendance.shift!.displayRange,
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.timer_outlined,
                label: 'Durasi Kerja',
                value: attendance.workDuration != null
                    ? '${attendance.workDuration} menit'
                    : '-',
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.hourglass_bottom_rounded,
                label: 'Keterlambatan',
                value: attendance.isLate
                    ? '${attendance.lateDuration ?? 0} menit'
                    : 'Tidak terlambat',
                iconColor:
                    attendance.isLate ? AppColors.amber : AppColors.green,
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.notes_rounded,
                label: 'Catatan',
                value: (attendance.notes == null || attendance.notes!.isEmpty)
                    ? '-'
                    : attendance.notes!,
              ),
            ],
          ),
        ),
        if (attendance.hasLocationEvidence) ...[
          const SizedBox(height: 18),
          const SectionTitle(title: 'Bukti Lokasi'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.login_rounded,
                  label: 'Koordinat Masuk',
                  value: attendance.checkInLocationLabel,
                ),
                if (attendance.checkInDistance != null) ...[
                  const Divider(height: 1),
                  InfoRow(
                    icon: Icons.near_me_rounded,
                    label: 'Jarak Saat Masuk',
                    value:
                        '${attendance.checkInDistance!.toStringAsFixed(0)} m dari kantor',
                    iconColor: AppColors.green,
                  ),
                ],
                if (attendance.checkInAccuracy != null) ...[
                  const Divider(height: 1),
                  InfoRow(
                    icon: Icons.gps_fixed_rounded,
                    label: 'Akurasi GPS Masuk',
                    value:
                        '±${attendance.checkInAccuracy!.toStringAsFixed(0)} m',
                  ),
                ],
                if (attendance.checkOutLatitude != null) ...[
                  const Divider(height: 1),
                  InfoRow(
                    icon: Icons.logout_rounded,
                    label: 'Koordinat Keluar',
                    value: attendance.checkOutLocationLabel,
                  ),
                ],
                if (attendance.checkOutDistance != null) ...[
                  const Divider(height: 1),
                  InfoRow(
                    icon: Icons.near_me_rounded,
                    label: 'Jarak Saat Keluar',
                    value:
                        '${attendance.checkOutDistance!.toStringAsFixed(0)} m dari kantor',
                    iconColor: AppColors.green,
                  ),
                ],
                if (attendance.checkOutAccuracy != null) ...[
                  const Divider(height: 1),
                  InfoRow(
                    icon: Icons.gps_fixed_rounded,
                    label: 'Akurasi GPS Keluar',
                    value:
                        '±${attendance.checkOutAccuracy!.toStringAsFixed(0)} m',
                  ),
                ],
              ],
            ),
          ),
        ],
        if (attendance.photo != null && attendance.photo!.isNotEmpty) ...[
          const SizedBox(height: 18),
          const SectionTitle(title: 'Foto Check-In'),
          _photoCard(attendance.photo!),
        ],
        if (attendance.checkOutPhoto != null &&
            attendance.checkOutPhoto!.isNotEmpty) ...[
          const SizedBox(height: 18),
          const SectionTitle(title: 'Foto Check-Out'),
          _photoCard(attendance.checkOutPhoto!),
        ],
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 17, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Data absensi telah tercatat pada sistem dan tidak dapat diubah dari aplikasi.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _timeBox(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white.withOpacity(0.8)),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.65),
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _photoCard(String path) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          _photoUrl(path),
          width: double.infinity,
          height: 260,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: double.infinity,
            height: 220,
            color: const Color(0xFFF1F5F9),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.broken_image_outlined,
                  size: 36,
                  color: AppColors.textMuted,
                ),
                SizedBox(height: 8),
                Text(
                  'Foto tidak dapat dimuat',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _photoUrl(String photoPath) {
    return '${AppConstants.baseUrl}/storage/$photoPath';
  }
}
