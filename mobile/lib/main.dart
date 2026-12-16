import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:attendance_mobile/core/config/app_config.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/providers/auth_provider.dart';
import 'package:attendance_mobile/providers/attendance_provider.dart';
import 'package:attendance_mobile/providers/request_provider.dart';
import 'package:attendance_mobile/providers/admin_provider.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/screens/admin_dashboard_screen.dart';
import 'package:attendance_mobile/presentation/screens/admin_login_screen.dart';
import 'package:attendance_mobile/presentation/screens/dashboard_screen.dart';
import 'package:attendance_mobile/presentation/screens/karyawan_login_screen.dart';
import 'package:attendance_mobile/presentation/screens/role_selection_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Kedua aplikasi memakai tema gelap: ikon status bar putih transparan
  // agar tetap terbaca di atas kanvas gelap.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF060810),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  // Muat data locale Indonesia agar DateFormat(..., 'id_ID') tidak
  // melempar LocaleDataException saat layar pertama kali dibuka.
  await initializeDateFormatting('id_ID');
  runApp(const AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => RequestProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(admin: AppConfig.isAdmin),
        // Paksa kecerahan sistem gelap agar keyboard, panel notifikasi,
        // dan UI sistem lain mengikuti tema aplikasi.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(platformBrightness: Brightness.dark),
          child: child ?? const SizedBox.shrink(),
        ),
        locale: const Locale('id'),
        supportedLocales: const [Locale('id'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const AuthWrapper(),
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final auth = context.read<AuthProvider>();
    try {
      await auth.initialize();
    } catch (e) {
      debugPrint('CEK SESI GAGAL: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(22),
                ),
                child:Icon(
                  Icons.fact_check_rounded,
                  size: 36,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'AttendanceSys',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 16),
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            ],
          ),
        ),
      );
    }

    final auth = context.watch<AuthProvider>();

    if (!auth.isAuthenticated) {
      if (AppConfig.isAdmin) {
        return const AdminLoginScreen();
      }
      if (AppConfig.hasRole) {
        return const KaryawanLoginScreen();
      }
      return const RoleSelectionScreen();
    }

    if (auth.role == 'admin') {
      return const AdminDashboardScreen();
    }
    return const DashboardScreen();
  }
}
