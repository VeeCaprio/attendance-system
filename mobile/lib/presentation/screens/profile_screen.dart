import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/config/app_config.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/providers/auth_provider.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          final user = auth.user;
          final employee = auth.employee;
          final admin = AppConfig.isAdmin || auth.role == 'admin';

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              GradientHeader(
                admin: admin,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 26),
                    child: Column(
                      children: [
                        InitialsAvatar(
                          name: user?.name ?? '?',
                          radius: 38,
                          admin: admin,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          user?.name ?? '-',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          user?.email ?? '-',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withOpacity(0.72),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.13),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.12),
                            ),
                          ),
                          child: Text(
                            admin ? 'ADMINISTRATOR' : 'KARYAWAN',
                            style: const TextStyle(
                              fontSize: 9.5,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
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
                    const SectionTitle(title: 'Informasi Akun'),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          InfoRow(
                            icon: Icons.work_outline_rounded,
                            label: 'Divisi',
                            value: employee?.divisionName ?? '-',
                          ),
                          const Divider(height: 1),
                          InfoRow(
                            icon: Icons.schedule_rounded,
                            label: 'Shift',
                            value: employee?.shiftName ?? '-',
                          ),
                          const Divider(height: 1),
                          InfoRow(
                            icon: Icons.phone_outlined,
                            label: 'Telepon',
                            value: employee?.phone ?? '-',
                          ),
                          const Divider(height: 1),
                          InfoRow(
                            icon: Icons.location_on_outlined,
                            label: 'Alamat',
                            value: employee?.address ?? '-',
                          ),
                          const Divider(height: 1),
                          InfoRow(
                            icon: Icons.event_outlined,
                            label: 'Tanggal Bergabung',
                            value: Formatters.date(
                              employee?.joinDate,
                              pattern: 'dd MMMM yyyy',
                            ),
                          ),
                          const Divider(height: 1),
                          InfoRow(
                            icon: employee?.isActive == true
                                ? Icons.verified_outlined
                                : Icons.block_outlined,
                            label: 'Status Kepegawaian',
                            value:
                                employee?.isActive == true ? 'Aktif' : 'Nonaktif',
                            iconColor: employee?.isActive == true
                                ? AppColors.green
                                : AppColors.red,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          InfoRow(
                            icon: Icons.info_outline_rounded,
                            label: 'Aplikasi',
                            value: AppConfig.appName,
                          ),
                          const Divider(height: 1),
                          const InfoRow(
                            icon: Icons.verified_user_outlined,
                            label: 'Versi',
                            value: '2.0.0',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.changePassword),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 50),
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.border),
                          backgroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.lock_reset_rounded, size: 19),
                        label: const Text('Ganti Password'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: auth.isLoading
                            ? null
                            : () => _confirmLogout(context, auth),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.red,
                          minimumSize: const Size(0, 52),
                        ),
                        icon: auth.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.logout_rounded, size: 19),
                        label: const Text('Keluar dari Akun'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Center(
                      child: Text(
                        'AttendanceSys • Sistem Absensi Karyawan',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, AuthProvider auth) async {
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
