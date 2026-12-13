import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/config/app_config.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/data/models/shift_model.dart';
import 'package:attendance_mobile/providers/attendance_provider.dart';
import 'package:attendance_mobile/providers/auth_provider.dart';
import 'package:attendance_mobile/providers/request_provider.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AttendanceProvider>().loadAttendances();
      context.read<RequestProvider>().loadRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer3<AuthProvider, AttendanceProvider, RequestProvider>(
        builder: (context, auth, attendance, request, child) {
          final employee = auth.employee;
          final today = attendance.todayAttendance;
          final defaultShift = attendance.defaultShiftFor(employee);
          final present = attendance.attendances
              .where((item) => item.status == 'hadir')
              .length;
          final late =
              attendance.attendances.where((item) => item.isLate).length;

          return RefreshIndicator(
            onRefresh: () => Future.wait([
              attendance.loadAttendances(),
              request.loadRequests(),
            ]),
            child: ListView(
              padding: EdgeInsets.zero,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                GradientHeader(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Selamat datang,',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.white.withOpacity(0.68),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      employee?.name ?? 'Karyawan',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InitialsAvatar(
                                name: employee?.name ?? 'K',
                                radius: 23,
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                tooltip: 'Keluar',
                                onPressed: () => _confirmLogout(context, auth),
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withOpacity(0.12),
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(
                                  Icons.logout_rounded,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _headerChip(
                                Icons.calendar_today_rounded,
                                Formatters.date(
                                  DateTime.now().toIso8601String(),
                                  pattern: 'EEEE, dd MMM yyyy',
                                ),
                              ),
                              if (employee?.divisionName != null)
                                _headerChip(
                                  Icons.work_outline_rounded,
                                  employee!.divisionName!,
                                ),
                              if (employee?.shiftName != null ||
                                  defaultShift != null)
                                _headerChip(
                                  Icons.schedule_rounded,
                                  defaultShift == null
                                      ? employee!.shiftName!
                                      : 'Shift ${defaultShift.shortName} • '
                                          '${defaultShift.rangeLabel}',
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _todayCard(context, attendance, today, defaultShift),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              label: 'Hadir',
                              value: '$present',
                              icon: Icons.check_circle_outline_rounded,
                              color: AppColors.green,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatCard(
                              label: 'Terlambat',
                              value: '$late',
                              icon: Icons.schedule_rounded,
                              color: AppColors.amber,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatCard(
                              label: 'Total Data',
                              value: '${attendance.attendances.length}',
                              icon: Icons.bar_chart_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SectionTitle(
                        title: 'Pengajuan Saya',
                        actionLabel: 'Lihat semua',
                        onAction: () => _openRequests(context),
                      ),
                      _requestSummaryCard(context, request),
                      const SizedBox(height: 24),
                      const SectionTitle(title: 'Akses Cepat'),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.55,
                        children: [
                          QuickActionTile(
                            icon: Icons.fact_check_outlined,
                            label: 'Pengajuan Saya',
                            subtitle: 'Cuti, izin & sakit',
                            color: AppColors.primary,
                            onTap: () => _openRequests(context),
                          ),
                          QuickActionTile(
                            icon: Icons.event_note_rounded,
                            label: 'Buat Cuti',
                            subtitle: 'Ajukan cuti',
                            color: const Color(0xFF7C3AED),
                            onTap: () => _openForm(context, AppRoutes.leave),
                          ),
                          QuickActionTile(
                            icon: Icons.medical_services_outlined,
                            label: 'Izin/Sakit',
                            subtitle: 'Ajukan izin atau sakit',
                            color: AppColors.accent,
                            onTap: () =>
                                _openForm(context, AppRoutes.permission),
                          ),
                          QuickActionTile(
                            icon: Icons.campaign_outlined,
                            label: 'Pengumuman',
                            subtitle: 'Info terbaru',
                            color: AppColors.amber,
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.announcement),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SectionTitle(
                        title: 'Riwayat Terbaru',
                        actionLabel: 'Lihat semua',
                        onAction: () =>
                            Navigator.of(context).pushNamed(AppRoutes.history),
                      ),
                      if (attendance.isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 30),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (attendance.error != null)
                        AppCard(
                          child: ErrorState(
                            message: attendance.error!,
                            onRetry: attendance.loadAttendances,
                          ),
                        )
                      else if (attendance.attendances.isEmpty)
                        const AppCard(
                          child: EmptyState(
                            icon: Icons.event_busy_rounded,
                            title: 'Belum ada riwayat',
                            message:
                                'Absensi pertama Anda akan muncul di sini.',
                          ),
                        )
                      else
                        ...attendance.attendances
                            .take(5)
                            .map((item) => _attendanceItem(context, item)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Consumer<RequestProvider>(
        builder: (context, request, child) => NavigationBar(
          selectedIndex: 0,
          height: 68,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          indicatorColor: AppColors.primary.withOpacity(0.10),
          onDestinationSelected: (index) {
            switch (index) {
              case 1:
                Navigator.of(context).pushNamed(AppRoutes.history);
                break;
              case 2:
                _openRequests(context);
                break;
              case 3:
                Navigator.of(context).pushNamed(AppRoutes.profile);
                break;
            }
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            const NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: request.pendingRequestCount > 0,
                label: Text('${request.pendingRequestCount}'),
                child: const Icon(Icons.fact_check_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: request.pendingRequestCount > 0,
                label: Text('${request.pendingRequestCount}'),
                child: const Icon(Icons.fact_check_rounded),
              ),
              label: 'Pengajuan',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openRequests(BuildContext context) async {
    await Navigator.of(context).pushNamed(AppRoutes.requests);
    if (!context.mounted) return;
    await context.read<RequestProvider>().loadRequests();
  }

  Future<void> _openForm(BuildContext context, String route) async {
    await Navigator.of(context).pushNamed(route);
    if (!context.mounted) return;
    await context.read<RequestProvider>().loadRequests();
  }

  Widget _requestSummaryCard(BuildContext context, RequestProvider request) {
    final pending = request.pendingRequestCount;
    final isLoading = request.isLoadingRequests &&
        request.totalRequestCount == 0 &&
        request.leaveError == null &&
        request.permissionError == null;
    final error = request.leaveError ?? request.permissionError;
    final subtitle = isLoading
        ? 'Memuat data pengajuan...'
        : error != null
            ? 'Sebagian data pengajuan gagal dimuat.'
            : pending > 0
                ? '$pending pengajuan menunggu persetujuan admin'
                : request.totalRequestCount == 0
                    ? 'Belum ada pengajuan. Mulai dari cuti atau izin.'
                    : 'Semua pengajuan sudah diproses admin';

    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: () => _openRequests(context),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.fact_check_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Pengajuan',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.35,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _requestMetric(
                  'Menunggu',
                  pending,
                  AppColors.amber,
                ),
              ),
              Expanded(
                child: _requestMetric(
                  'Disetujui',
                  request.approvedRequestCount,
                  AppColors.green,
                ),
              ),
              Expanded(
                child: _requestMetric(
                  'Ditolak',
                  request.rejectedRequestCount,
                  AppColors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _requestMetric(String label, int value, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: color,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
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
              color: Colors.white.withOpacity(0.88),
            ),
          ),
        ],
      ),
    );
  }

  Widget _todayCard(
    BuildContext context,
    AttendanceProvider attendance,
    AttendanceModel? today,
    ShiftModel? defaultShift,
  ) {
    final isCompleted = today?.checkOut != null;
    final isCheckOut = today?.checkIn != null && today?.checkOut == null;
    final activeShift = today?.shift ?? defaultShift;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Absensi Hari Ini',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              StatusPill(
                label: isCompleted
                    ? 'Selesai'
                    : isCheckOut
                        ? 'Sudah Masuk'
                        : 'Belum Absen',
                color: isCompleted
                    ? AppColors.green
                    : isCheckOut
                        ? AppColors.amber
                        : AppColors.textMuted,
                icon: isCompleted
                    ? Icons.check_circle_rounded
                    : isCheckOut
                        ? Icons.timelapse_rounded
                        : Icons.schedule_rounded,
              ),
            ],
          ),
          if (today?.isLate == true) ...[
            const SizedBox(height: 8),
            const StatusPill(
              label: 'Terlambat',
              color: AppColors.red,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          const SizedBox(height: 14),
          if (activeShift != null) ...[
            _shiftBanner(activeShift, scheduledOnly: today == null),
            const SizedBox(height: 12),
          ],
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _timeBlock(
                    'Masuk',
                    Formatters.time(today?.checkIn),
                    Icons.login_rounded,
                    AppColors.green,
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: AppColors.border,
                ),
                Expanded(
                  child: _timeBlock(
                    'Keluar',
                    Formatters.time(today?.checkOut),
                    Icons.logout_rounded,
                    AppColors.red,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (isCompleted)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.greenSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    size: 18,
                    color: AppColors.green,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Absensi selesai • keluar ${Formatters.time(today!.checkOut)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.green,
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
                    : () => Navigator.of(context).pushNamed(AppRoutes.checkin),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isCheckOut ? AppColors.amber : AppColors.green,
                ),
                icon: Icon(
                  isCheckOut ? Icons.logout_rounded : Icons.fingerprint_rounded,
                  size: 20,
                ),
                label: Text(
                  isCheckOut ? 'Check-Out Sekarang' : 'Check-In Sekarang',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _shiftBanner(ShiftModel shift, {required bool scheduledOnly}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.schedule_rounded,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${scheduledOnly ? 'Jadwal' : 'Shift'}: ${shift.shortName} • '
              '${shift.displayRange}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeBlock(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: AppColors.textPrimary,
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
    final isPresent = attendance.status == 'hadir';

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context)
          .pushNamed('${AppRoutes.attendanceDetail}/${attendance.id}'),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 52,
            decoration: BoxDecoration(
              color: isPresent
                  ? AppColors.green.withOpacity(0.10)
                  : AppColors.amber.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: isPresent ? AppColors.green : AppColors.amber,
                  ),
                ),
                Text(
                  month.toUpperCase(),
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: (isPresent ? AppColors.green : AppColors.amber)
                        .withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${Formatters.time(attendance.checkIn)} - ${Formatters.time(attendance.checkOut)}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (attendance.isLate)
                      const StatusPill(
                        label: 'Terlambat',
                        color: AppColors.amber,
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  attendance.shiftName == null
                      ? 'Shift -'
                      : 'Shift ${attendance.shiftName} • '
                          '${attendance.shift?.rangeLabel ?? '-'}',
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

  Future<void> _confirmLogout(
    BuildContext context,
    AuthProvider auth,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari aplikasi?'),
        content: const Text('Anda perlu login kembali untuk membuka absensi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await auth.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppConfig.logoutRoute,
      (route) => false,
    );
  }
}
