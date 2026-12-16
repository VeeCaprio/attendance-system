import 'package:flutter/material.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0B1220),
              Color(0xFF172554),
              Color(0xFF1D4ED8),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -100,
              right: -70,
              child: _circle(260, Colors.white.withOpacity(0.05)),
            ),
            Positioned(
              bottom: -120,
              left: -90,
              child: _circle(300, Colors.white.withOpacity(0.04)),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.16),
                            ),
                          ),
                          child: const Icon(
                            Icons.fact_check_rounded,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'AttendanceSys',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Sistem absensi karyawan yang cepat, aman, dan mudah digunakan.',
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.55,
                            color: Colors.white.withOpacity(0.68),
                          ),
                        ),
                        const SizedBox(height: 34),
                        Text(
                          'Pilih akses Anda',
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withOpacity(0.55),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _RoleCard(
                          title: 'Masuk sebagai Karyawan',
                          subtitle:
                              'Absensi harian, riwayat, cuti, izin, dan pengumuman.',
                          icon: Icons.badge_rounded,
                          accent: AppColors.accent,
                          onTap: () {
                            AppColors.applyHeliosBlue();
                            Navigator.of(context)
                                .pushNamed(AppRoutes.karyawanLogin);
                          },
                        ),
                        const SizedBox(height: 12),
                        _RoleCard(
                          title: 'Masuk sebagai Admin',
                          subtitle:
                              'Pantau kehadiran dan kelola operasional absensi.',
                          icon: Icons.admin_panel_settings_rounded,
                          accent: const Color(0xFFF43F5E),
                          onTap: () {
                            // Panel admin memakai palet Helios (gelap + pink).
                            AppColors.applyHelios();
                            Navigator.of(context)
                                .pushNamed(AppRoutes.adminLogin);
                          },
                        ),
                        const SizedBox(height: 30),
                        Center(
                          child: Text(
                            'AttendanceSys • v2.0',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.6,
                              color: Colors.white.withOpacity(0.42),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 25, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style:TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style:TextStyle(
                        fontSize: 11.5,
                        height: 1.4,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
             Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
