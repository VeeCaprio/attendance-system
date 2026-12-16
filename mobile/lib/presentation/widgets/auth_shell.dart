import 'package:flutter/material.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';

class AuthShell extends StatelessWidget {
  final bool admin;
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget form;
  final VoidCallback? onBack;

  const AuthShell({
    super.key,
    required this.admin,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.form,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    // Gradien login admin mengikuti gaya Helios (gelap + kilau magenta).
    final colors = admin
        ? const [Color(0xFF150A10), Color(0xFF2C1224), Color(0xFF8E2A5E)]
        : const [Color(0xFF172554), Color(0xFF1D4ED8), Color(0xFF2563EB)];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -90,
              right: -60,
              child: _circle(230, Colors.white.withOpacity(0.06)),
            ),
            Positioned(
              bottom: -110,
              left: -80,
              child: _circle(260, Colors.white.withOpacity(0.05)),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (onBack != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              onPressed: onBack,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.10),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                          ),
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.18),
                            ),
                          ),
                          child: Icon(
                            icon,
                            size: 34,
                            color: admin ? AppColors.accent : Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 30,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: Colors.white.withOpacity(0.72),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            // Kartu form: gelap untuk admin Helios, putih karyawan.
                            color: admin ? AppColors.surface : Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 40,
                                offset: Offset(0, 18),
                              ),
                            ],
                          ),
                          child: form,
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'AttendanceSys • v2.0',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 0.6,
                            color: Colors.white.withOpacity(0.50),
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

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
