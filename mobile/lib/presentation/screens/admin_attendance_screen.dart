import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/constants/app_constants.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/providers/admin_provider.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class AdminAttendanceScreen extends StatefulWidget {
  const AdminAttendanceScreen({super.key});

  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _load();
    });
  }

  String get _dateParam => '${_selectedDate.year.toString().padLeft(4, '0')}-'
      '${_selectedDate.month.toString().padLeft(2, '0')}-'
      '${_selectedDate.day.toString().padLeft(2, '0')}';

  Future<void> _load() async {
    await context.read<AdminProvider>().loadAttendances(date: _dateParam);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() => _selectedDate = picked);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitor Absensi'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Consumer<AdminProvider>(
        builder: (context, admin, child) {
          if (admin.isLoadingAttendances && admin.attendances.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (admin.attendancesError != null && admin.attendances.isEmpty) {
            return ErrorState(
              message: admin.attendancesError!,
              onRetry: _load,
            );
          }

          final present =
              admin.attendances.where((item) => item.status == 'hadir').length;
          final late = admin.attendances.where((item) => item.isLate).length;
          final completed =
              admin.attendances.where((item) => item.checkOut != null).length;

          return RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickDate,
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calendar_month_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tanggal monitoring',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                DateFormat('EEEE, dd MMMM yyyy', 'id_ID')
                                    .format(_selectedDate),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.unfold_more_rounded,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _summaryMetric(
                          'Catatan',
                          '${admin.attendances.length}',
                          Icons.event_available_rounded,
                          AppColors.primary,
                        ),
                      ),
                      _divider(),
                      Expanded(
                        child: _summaryMetric(
                          'Hadir',
                          '$present',
                          Icons.check_circle_outline_rounded,
                          AppColors.green,
                        ),
                      ),
                      _divider(),
                      Expanded(
                        child: _summaryMetric(
                          'Terlambat',
                          '$late',
                          Icons.schedule_rounded,
                          AppColors.amber,
                        ),
                      ),
                      _divider(),
                      Expanded(
                        child: _summaryMetric(
                          'Selesai',
                          '$completed',
                          Icons.verified_outlined,
                          AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SectionTitle(
                  title: 'Daftar Absensi',
                  actionLabel: admin.isLoadingAttendances ? null : 'Muat ulang',
                  onAction: _load,
                ),
                if (admin.attendances.isEmpty)
                  const AppCard(
                    child: EmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'Belum ada absensi',
                      message:
                          'Tidak ada catatan absensi karyawan pada tanggal yang dipilih.',
                    ),
                  )
                else
                  ...admin.attendances.map(_attendanceItem),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 38,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: AppColors.border,
    );
  }

  Widget _summaryMetric(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _attendanceItem(AttendanceModel attendance) {
    final name = attendance.employeeName ?? 'Karyawan';
    final subtitle = [
      if (attendance.employeeDivision != null) attendance.employeeDivision!,
      if (attendance.shiftName != null)
        attendance.shift == null
            ? attendance.shiftName!
            : '${attendance.shiftName} (${attendance.shift!.rangeLabel})',
    ].join(' • ');

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () => _showAttendanceDialog(attendance),
      child: Row(
        children: [
          _attendanceAvatar(attendance, name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    StatusPill(
                      label: attendance.isLate ? 'Terlambat' : 'Hadir',
                      color:
                          attendance.isLate ? AppColors.amber : AppColors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle.isEmpty ? 'Tanpa divisi' : subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.login_rounded,
                      size: 13,
                      color: AppColors.green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      Formatters.time(attendance.checkIn),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.logout_rounded,
                      size: 13,
                      color: AppColors.red,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      Formatters.time(attendance.checkOut),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }

  Widget _attendanceAvatar(AttendanceModel attendance, String name) {
    if (attendance.photo != null && attendance.photo!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          '${AppConstants.baseUrl}/storage/${attendance.photo}',
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              InitialsAvatar(name: name, radius: 22),
        ),
      );
    }
    return InitialsAvatar(name: name, radius: 22);
  }

  void _showAttendanceDialog(AttendanceModel attendance) {
    final name = attendance.employeeName ?? 'Karyawan';
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 620),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text(
                    '${Formatters.date(attendance.date, pattern: 'EEEE, dd MMMM yyyy')} • '
                    '${Formatters.time(attendance.checkIn)} - ${Formatters.time(attendance.checkOut)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child:
                        attendance.photo != null && attendance.photo!.isNotEmpty
                            ? Image.network(
                                '${AppConstants.baseUrl}/storage/${attendance.photo}',
                                width: double.infinity,
                                height: 320,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _photoFallback(),
                              )
                            : _photoFallback(),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StatusPill(
                        label: attendance.isLate ? 'Terlambat' : 'Hadir',
                        color: attendance.isLate
                            ? AppColors.amber
                            : AppColors.green,
                      ),
                      if (attendance.shiftName != null)
                        StatusPill(
                          label: attendance.shift == null
                              ? attendance.shiftName!
                              : '${attendance.shiftName} • '
                                  '${attendance.shift!.rangeLabel}',
                          color: AppColors.primary,
                        ),
                      if (attendance.workDuration != null)
                        StatusPill(
                          label: '${attendance.workDuration} menit kerja',
                          color: AppColors.accent,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoFallback() {
    return Container(
      width: double.infinity,
      height: 220,
      color: const Color(0xFFF1F5F9),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            size: 34,
            color: AppColors.textMuted,
          ),
          SizedBox(height: 8),
          Text(
            'Foto tidak tersedia',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
