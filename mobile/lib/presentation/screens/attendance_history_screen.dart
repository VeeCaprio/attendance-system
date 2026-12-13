import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/providers/attendance_provider.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  String _filter = 'all';

  static const _filters = <String, String>{
    'all': 'Semua',
    'hadir': 'Hadir',
    'terlambat': 'Terlambat',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AttendanceProvider>().loadAttendances();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Absensi'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () =>
                context.read<AttendanceProvider>().loadAttendances(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Consumer<AttendanceProvider>(
        builder: (context, attendance, child) {
          if (attendance.isLoading && attendance.attendances.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (attendance.error != null && attendance.attendances.isEmpty) {
            return ErrorState(
              message: attendance.error!,
              onRetry: attendance.loadAttendances,
            );
          }
          if (attendance.attendances.isEmpty) {
            return const EmptyState(
              icon: Icons.history_rounded,
              title: 'Belum ada riwayat absensi',
              message:
                  'Lakukan check-in pertama Anda melalui menu beranda. Riwayat akan tampil di sini.',
            );
          }

          final present = attendance.attendances
              .where((item) => item.status == 'hadir')
              .length;
          final late =
              attendance.attendances.where((item) => item.isLate).length;
          final filtered = _filteredItems(attendance.attendances);

          return RefreshIndicator(
            onRefresh: attendance.loadAttendances,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _summary(
                          'Total',
                          '${attendance.attendances.length}',
                          Icons.event_available_rounded,
                          AppColors.primary,
                        ),
                      ),
                      _summaryDivider(),
                      Expanded(
                        child: _summary(
                          'Hadir',
                          '$present',
                          Icons.check_circle_outline_rounded,
                          AppColors.green,
                        ),
                      ),
                      _summaryDivider(),
                      Expanded(
                        child: _summary(
                          'Terlambat',
                          '$late',
                          Icons.schedule_rounded,
                          AppColors.amber,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _filterBar(present, late, attendance.attendances.length),
                const SizedBox(height: 18),
                SectionTitle(
                  title: _filter == 'all'
                      ? 'Semua Absensi'
                      : 'Absensi ${_filters[_filter]}',
                ),
                if (filtered.isEmpty)
                  AppCard(
                    child: EmptyState(
                      icon: Icons.filter_alt_off_rounded,
                      title: 'Tidak ada data',
                      message: _filter == 'terlambat'
                          ? 'Tidak ada absensi terlambat pada periode ini.'
                          : 'Tidak ada absensi yang cocok dengan filter ini.',
                    ),
                  )
                else
                  ...filtered.map((item) => _attendanceItem(context, item)),
              ],
            ),
          );
        },
      ),
    );
  }

  List<AttendanceModel> _filteredItems(List<AttendanceModel> items) {
    switch (_filter) {
      case 'hadir':
        return items.where((item) => item.status == 'hadir').toList();
      case 'terlambat':
        return items.where((item) => item.isLate).toList();
      default:
        return items;
    }
  }

  Widget _filterBar(int present, int late, int total) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.entries.map((entry) {
          final count = switch (entry.key) {
            'hadir' => present,
            'terlambat' => late,
            _ => total,
          };
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _filterChip(
              label: entry.value,
              count: count,
              selected: _filter == entry.key,
              onTap: () => setState(() => _filter = entry.key),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required int count,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final color = label == 'Terlambat' ? AppColors.amber : AppColors.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.12) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? color.withOpacity(0.55) : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: selected ? color : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? color.withOpacity(0.16)
                    : AppColors.border.withOpacity(0.55),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? color : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryDivider() {
    return Container(
      width: 1,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: AppColors.border,
    );
  }

  Widget _summary(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _attendanceItem(BuildContext context, AttendanceModel attendance) {
    final parsed = Formatters.parseLocal(attendance.date);
    final day = parsed != null ? DateFormat('dd').format(parsed) : '--';
    final month =
        parsed != null ? DateFormat('MMM', 'id_ID').format(parsed) : '';
    final weekday =
        parsed != null ? DateFormat('EEEE', 'id_ID').format(parsed) : '';
    final isPresent = attendance.status == 'hadir';
    final accentColor = isPresent ? AppColors.green : AppColors.amber;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context)
          .pushNamed('${AppRoutes.attendanceDetail}/${attendance.id}'),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 58,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: accentColor,
                  ),
                ),
                Text(
                  month.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: accentColor.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        weekday.isEmpty
                            ? 'Absensi'
                            : weekday[0].toUpperCase() + weekday.substring(1),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    StatusPill(
                      label: isPresent ? 'Hadir' : attendance.status,
                      color: accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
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
                    const SizedBox(width: 12),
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
                    if (attendance.isLate) ...[
                      const SizedBox(width: 8),
                      const StatusPill(
                        label: 'Terlambat',
                        color: AppColors.amber,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  attendance.shiftName == null
                      ? 'Shift -'
                      : 'Shift ${attendance.shiftName} • '
                          '${attendance.shift?.rangeLabel ?? '-'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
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
}
