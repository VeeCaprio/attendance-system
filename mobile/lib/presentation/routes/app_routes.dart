import 'package:flutter/material.dart';
import 'package:attendance_mobile/presentation/screens/login_screen.dart';
import 'package:attendance_mobile/presentation/screens/dashboard_screen.dart';
import 'package:attendance_mobile/presentation/screens/admin_dashboard_screen.dart';
import 'package:attendance_mobile/presentation/screens/admin_attendance_screen.dart';
import 'package:attendance_mobile/presentation/screens/admin_approval_screen.dart';
import 'package:attendance_mobile/presentation/screens/checkin_screen.dart';
import 'package:attendance_mobile/presentation/screens/attendance_history_screen.dart';
import 'package:attendance_mobile/presentation/screens/leave_request_screen.dart';
import 'package:attendance_mobile/presentation/screens/permission_request_screen.dart';
import 'package:attendance_mobile/presentation/screens/request_center_screen.dart';
import 'package:attendance_mobile/presentation/screens/profile_screen.dart';
import 'package:attendance_mobile/presentation/screens/role_selection_screen.dart';
import 'package:attendance_mobile/presentation/screens/admin_login_screen.dart';
import 'package:attendance_mobile/presentation/screens/announcement_detail_screen.dart';
import 'package:attendance_mobile/presentation/screens/announcement_screen.dart';
import 'package:attendance_mobile/presentation/screens/attendance_detail_screen.dart';
import 'package:attendance_mobile/presentation/screens/karyawan_login_screen.dart';
import 'package:attendance_mobile/presentation/screens/leave_request_detail_screen.dart';
import 'package:attendance_mobile/presentation/screens/permission_request_detail_screen.dart';
import 'package:attendance_mobile/presentation/screens/admin_recap_screen.dart';
import 'package:attendance_mobile/presentation/screens/change_password_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String roleSelection = '/role-selection';
  static const String adminLogin = '/admin-login';
  static const String karyawanLogin = '/karyawan-login';
  static const String dashboard = '/dashboard';
  static const String adminDashboard = '/admin-dashboard';
  static const String adminAttendance = '/admin-attendance';
  static const String adminApproval = '/admin-approval';
  static const String adminRecap = '/admin-recap';
  static const String adminApprovalPermission = '/admin-approval-permission';
  static const String karyawanDashboard = '/karyawan-dashboard';
  static const String checkin = '/checkin';
  static const String history = '/history';
  static const String leave = '/leave';
  static const String permission = '/permission';
  static const String requests = '/requests';
  static const String requestsPermission = '/requests-permission';
  static const String profile = '/profile';
  static const String changePassword = '/change-password';
  static const String announcement = '/announcement';
  static const String attendanceDetail = '/attendance-detail';
  static const String leaveDetail = '/leave-detail';
  static const String permissionDetail = '/permission-detail';
  static const String announcementDetailRoute = '/announcement-detail';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final name = settings.name ?? '';

    // Detail routes dengan parameter ID
    if (name.startsWith('$attendanceDetail/')) {
      final id = int.tryParse(name.substring(attendanceDetail.length + 1));
      if (id != null) {
        return MaterialPageRoute(
            builder: (_) => AttendanceDetailScreen(attendanceId: id));
      }
    }
    if (name.startsWith('$leaveDetail/')) {
      final id = int.tryParse(name.substring(leaveDetail.length + 1));
      if (id != null) {
        return MaterialPageRoute(
            builder: (_) => LeaveRequestDetailScreen(leaveRequestId: id));
      }
    }
    if (name.startsWith('$permissionDetail/')) {
      final id = int.tryParse(name.substring(permissionDetail.length + 1));
      if (id != null) {
        return MaterialPageRoute(
            builder: (_) =>
                PermissionRequestDetailScreen(permissionRequestId: id));
      }
    }
    if (name.startsWith('$announcementDetailRoute/')) {
      final id =
          int.tryParse(name.substring(announcementDetailRoute.length + 1));
      if (id != null) {
        return MaterialPageRoute(
            builder: (_) => AnnouncementDetailScreen(announcementId: id));
      }
    }

    switch (name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case roleSelection:
        return MaterialPageRoute(builder: (_) => const RoleSelectionScreen());
      case adminLogin:
        return MaterialPageRoute(builder: (_) => const AdminLoginScreen());
      case karyawanLogin:
        return MaterialPageRoute(builder: (_) => const KaryawanLoginScreen());
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());
      case adminAttendance:
        return MaterialPageRoute(builder: (_) => const AdminAttendanceScreen());
      case adminApproval:
        return MaterialPageRoute(builder: (_) => const AdminApprovalScreen());
      case adminRecap:
        return MaterialPageRoute(builder: (_) => const AdminRecapScreen());
      case adminApprovalPermission:
        return MaterialPageRoute(
            builder: (_) => const AdminApprovalScreen(initialTab: 1));
      case karyawanDashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case checkin:
        return MaterialPageRoute(builder: (_) => const CheckInScreen());
      case history:
        return MaterialPageRoute(
            builder: (_) => const AttendanceHistoryScreen());
      case leave:
        return MaterialPageRoute(builder: (_) => const LeaveRequestScreen());
      case permission:
        return MaterialPageRoute(
            builder: (_) => const PermissionRequestScreen());
      case requests:
        return MaterialPageRoute(builder: (_) => const RequestCenterScreen());
      case requestsPermission:
        return MaterialPageRoute(
            builder: (_) => const RequestCenterScreen(initialTab: 1));
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case changePassword:
        return MaterialPageRoute(
            builder: (_) => const ChangePasswordScreen());
      case announcement:
        return MaterialPageRoute(builder: (_) => const AnnouncementScreen());
      default:
        return MaterialPageRoute(builder: (_) => const RoleSelectionScreen());
    }
  }
}
