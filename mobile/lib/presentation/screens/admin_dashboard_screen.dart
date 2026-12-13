import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/config/app_config.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/admin_summary_model.dart';
import 'package:attendance_mobile/data/models/attendance_model.dart';
import 'package:attendance_mobile/providers/admin_provider.dart';
import 'package:attendance_mobile/providers/auth_provider.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AdminProvider>().loadSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<AuthProvider, AdminProvider>(
        builder: (context, auth, admin, child) {
          final summary = admin.summary;

          return RefreshIndicator(
            onRefresh: admin.loadSummary,
            child: ListView(
              padding: EdgeInsets.zero,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                GradientHeader(
                  admin: true,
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
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.12,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(
                                                0.15,
                                              ),
                                            ),
                                          ),
                                          child: const Text(
                                            'ADMIN PANEL',
                                            style: TextStyle(
                                              fontSize: 9,
                                              letterSpacing: 1,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.accent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      auth.user?.name ?? 'Administrator',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      auth.user?.email ?? 'admin@company.com',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white.withOpacity(0.65),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InitialsAvatar(
                                name: auth.user?.name ?? 'Admin',
                                radius: 23,
                                admin: true,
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
                              _headerChip(
                                Icons.monitor_heart_outlined,
                                'Monitoring Organisasi',
                              ),
                              _headerChip(
                                Icons.verified_user_outlined,
                                'Akses Admin',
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
                      if (admin.isLoadingSummary && summary.date.isEmpty)
                        const AppCard(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 26),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        )
                      else if (admin.summaryError != null &&
                          summary.date.isEmpty)
                        AppCard(
                          child: ErrorState(
                            message: admin.summaryError!,
                            onRetry: admin.loadSummary,
                          ),
                        )
                      else ...[
                        _attendanceProgressCard(summary),
                        const SizedBox(height: 16),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.45,
                          children: [
                            StatCard(
                              label: 'Karyawan Aktif',
                              value: '${summary.activeEmployees}',
                              icon: Icons.groups_2_outlined,
                              color: AppColors.primary,
                            ),
                            StatCard(
                              label: 'Hadir Hari Ini',
                              value: '${summary.present}',
                              icon: Icons.how_to_reg_rounded,
                              color: AppColors.green,
                            ),
                            StatCard(
                              label: 'Terlambat',
                              value: '${summary.late}',
                              icon: Icons.schedule_rounded,
                              color: AppColors.amber,
                            ),
                            StatCard(
                              label: 'Menunggu',
                              value: '${summary.pendingTotal}',
                              icon: Icons.pending_actions_rounded,
                              color: const Color(0xFF7C3AED),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SectionTitle(
                          title: 'Persetujuan Menunggu',
                          actionLabel:
                              summary.pendingTotal > 0 ? 'Buka semua' : null,
                          onAction: () => _openApproval(context),
                        ),
                        AppCard(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: [
                              _approvalRow(
                                icon: Icons.event_note_rounded,
                                color: const Color(0xFF7C3AED),
                                label: 'Pengajuan Cuti',
                                count: summary.pendingLeave,
                                onTap: () => _openApproval(context),
                              ),
                              const Divider(height: 1, indent: 60),
                              _approvalRow(
                                icon: Icons.medical_services_outlined,
                                color: AppColors.accent,
                                label: 'Pengajuan Izin/Sakit',
                                count: summary.pendingPermission,
                                onTap: () => _openApproval(context, tab: 1),
                              ),
                            ],
                          ),
                        ),
                        if (summary.pendingTotal == 0)
                          const Padding(
                            padding: EdgeInsets.fromLTRB(4, 8, 4, 0),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.task_alt_rounded,
                                  size: 15,
                                  color: AppColors.green,
                                ),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Semua pengajuan sudah diproses.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.green,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 24),
                        SectionTitle(
                          title: 'Absensi Hari Ini',
                          actionLabel: 'Lihat semua',
                          onAction: () => Navigator.of(context)
                              .pushNamed(AppRoutes.adminAttendance),
                        ),
                        if (summary.todayAttendances.isEmpty)
                          const AppCard(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.event_busy_rounded,
                                  color: AppColors.textMuted,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Belum ada karyawan yang check-in hari ini.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...summary.todayAttendances
                              .take(5)
                              .map((item) => _attendanceRow(item)),
                        const SizedBox(height: 24),
                        const SectionTitle(title: 'Menu Admin'),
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
                              icon: Icons.monitor_heart_outlined,
                              label: 'Monitor Absensi',
                              subtitle: 'Semua karyawan',
                              color: AppColors.primary,
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.adminAttendance),
                            ),
                            QuickActionTile(
                              icon: Icons.insights_rounded,
                              label: 'Rekap Bulanan',
                              subtitle: 'Statistik & alpha',
                              color: const Color(0xFF0F766E),
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.adminRecap),
                            ),
                            QuickActionTile(
                              icon: Icons.fact_check_outlined,
                              label: 'Persetujuan',
                              subtitle: 'Cuti & izin',
                              color: const Color(0xFF7C3AED),
                              onTap: () => _openApproval(context),
                            ),
                            QuickActionTile(
                              icon: Icons.fingerprint_rounded,
                              label: 'Absensi Saya',
                              subtitle: 'Check-in / out',
                              color: AppColors.green,
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.checkin),
                            ),
                            QuickActionTile(
                              icon: Icons.campaign_outlined,
                              label: 'Pengumuman',
                              subtitle: 'Info terbaru',
                              color: AppColors.amber,
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.announcement),
                            ),
                            QuickActionTile(
                              icon: Icons.person_outline_rounded,
                              label: 'Profil',
                              subtitle: 'Akun & data',
                              color: AppColors.navy,
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.profile),
                            ),
                            QuickActionTile(
                              icon: Icons.admin_panel_settings_outlined,
                              label: 'Panel Web',
                              subtitle: 'Kelola data master',
                              color: AppColors.textMuted,
                              onTap: () => _showWebPanelInfo(context),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        height: 68,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        indicatorColor: AppColors.accent.withOpacity(0.14),
        onDestinationSelected: (index) {
          switch (index) {
            case 1:
              Navigator.of(context).pushNamed(AppRoutes.adminAttendance);
              break;
            case 2:
              _openApproval(context);
              break;
            case 3:
              Navigator.of(context).pushNamed(AppRoutes.profile);
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.monitor_heart_outlined),
            selectedIcon: Icon(Icons.monitor_heart_rounded),
            label: 'Monitor',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'Persetujuan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _attendanceProgressCard(AdminSummary summary) {
    final active = summary.activeEmployees;
    final present = summary.present;
    final ratio = active <= 0 ? 0.0 : (present / active).clamp(0.0, 1.0);

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kehadiran Hari Ini',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Persentase karyawan aktif yang sudah check-in.',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${(ratio * 100).round()}%',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio.toDouble(),
              minHeight: 9,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$present dari $active karyawan sudah masuk',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              if (summary.notCheckedIn > 0)
                StatusPill(
                  label: '${summary.notCheckedIn} belum',
                  color: AppColors.amber,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _approvalRow({
    required IconData icon,
    required Color color,
    required String label,
    required int count,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            StatusPill(
              label: count > 0 ? '$count menunggu' : 'Tidak ada',
              color: count > 0 ? AppColors.amber : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _attendanceRow(AttendanceModel attendance) {
    final name = attendance.employeeName ?? 'Karyawan';
    final subtitle = [
      if (attendance.employeeDivision != null) attendance.employeeDivision!,
      if (attendance.shiftName != null) attendance.shiftName!,
    ].join(' • ');

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.adminAttendance),
      child: Row(
        children: [
          InitialsAvatar(name: name, radius: 20),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle.isEmpty ? 'Tanpa divisi' : subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Formatters.time(attendance.checkIn),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              StatusPill(
                label: attendance.isLate ? 'Terlambat' : 'Hadir',
                color: attendance.isLate ? AppColors.amber : AppColors.green,
              ),
            ],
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

  void _showWebPanelInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Panel Web Admin'),
        content: const Text(
          'Pengelolaan data master (karyawan, divisi, shift, pengumuman, '
          'dan rekap absensi) dilakukan melalui panel web Filament. '
          'Aplikasi ini dipakai untuk monitoring harian dan persetujuan '
          'pengajuan karyawan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  Future<void> _openApproval(BuildContext context, {int tab = 0}) async {
    await Navigator.of(context).pushNamed(
      tab == 0 ? AppRoutes.adminApproval : AppRoutes.adminApprovalPermission,
    );
    if (!context.mounted) return;
    await context.read<AdminProvider>().loadSummary();
  }

  Future<void> _confirmLogout(
    BuildContext context,
    AuthProvider auth,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari aplikasi?'),
        content:
            const Text('Anda perlu login kembali untuk membuka panel admin.'),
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
