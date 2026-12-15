class AppConstants {
  // Default untuk Android Emulator: 10.0.2.2 adalah alias localhost host.
  // Untuk HP fisik / akses LAN, build dengan (port 8080 lewat portproxy):
  //   --dart-define=API_BASE_URL=http://192.168.1.5:8080
  // Untuk production, gunakan domain publik dengan HTTPS.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const String apiVersion = '/api/mobile/v1';

  // Endpoint Auth (Sesuai BRD/PRD Mobile)
  static const String login = '$apiVersion/auth/login';
  static const String logout = '$apiVersion/auth/logout';
  static const String me = '$apiVersion/auth/me';
  static const String changePassword = '$apiVersion/auth/change-password';

  // Endpoint Pengaturan Kantor
  static const String office = '$apiVersion/office';

  // Endpoint Dashboard
  static const String dashboard = '$apiVersion/dashboard';
  static const String todayAttendance = '$apiVersion/attendances/today';

  // Endpoint Attendances
  static const String attendances = '$apiVersion/attendances';
  static const String checkIn = '$apiVersion/attendances/check-in';
  static const String checkOut = '$apiVersion/attendances/check-out';
  static String attendanceDetail(int id) => '$attendances/$id';

  // Endpoint Shift Kerja
  static const String shifts = '$apiVersion/shifts';

  // Endpoint Leave Requests
  static const String leaveRequests = '$apiVersion/leave-requests';
  static String leaveRequestDetail(int id) => '$leaveRequests/$id';

  // Endpoint Permission Requests
  static const String permissionRequests = '$apiVersion/permission-requests';
  static String permissionRequestDetail(int id) => '$permissionRequests/$id';

  // Endpoint Announcements
  static const String announcements = '$apiVersion/announcements';
  static String announcementDetail(int id) => '$announcements/$id';

  // Endpoint Admin (khusus role admin)
  static const String adminSummary = '$apiVersion/admin/summary';
  static const String adminRecap = '$apiVersion/admin/recap';
  static const String adminAttendances = '$apiVersion/admin/attendances';
  static const String adminLeaveRequests = '$apiVersion/admin/leave-requests';
  static const String adminPermissionRequests =
      '$apiVersion/admin/permission-requests';
  static String adminLeaveStatus(int id) => '$adminLeaveRequests/$id/status';
  static String adminPermissionStatus(int id) =>
      '$adminPermissionRequests/$id/status';

  // Timeout request (detik)
  static const int connectTimeout = 30;
  static const int receiveTimeout = 30;
}
