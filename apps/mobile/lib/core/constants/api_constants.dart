class ApiConstants {
  // Use 10.0.2.2 for Android emulator (maps to host machine's localhost)
  // For physical device, replace with your machine's actual local network IP
  static const String baseUrl = 'http://10.0.2.2:5000/api';
  static const String socketUrl = 'http://10.0.2.2:5000';

  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String userEndpoint = '/user/profile';
  static const String dashboardStatsEndpoint = '/dashboard/stats';
  static const String historyEndpoint = '/dashboard/history';
  static const String dashboardAddEndpoint = '/dashboard/add';
  static const String recentEndpoint = '/dashboard/recent';
  static const String materialsEndpoint = '/dashboard/materials';
  static const String alertsEndpoint = '/dashboard/alerts';
}
