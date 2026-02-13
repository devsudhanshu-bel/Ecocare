class ApiConstants {
  // CONFIGURATION: Set this to your local IP for physical device testing
  // Use http://10.0.2.2:5000 for Android Emulator
  static const String _host = 'http://10.0.2.2:5000';

  static const String baseUrl = '$_host/api';
  static const String socketUrl = _host;

  // Authentication
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint =
      '/auth/signup'; // Standardized with backend
  static const String userEndpoint = '/user/profile';

  // Dashboard & Detections
  static const String dashboardStatsEndpoint = '/dashboard/stats';
  static const String historyEndpoint = '/dashboard/history';
  static const String dashboardAddEndpoint = '/dashboard/add';
  static const String recentEndpoint = '/dashboard/recent';
  static const String materialsEndpoint = '/dashboard/materials';
  static const String alertsEndpoint = '/dashboard/alerts';
  static const String accuracyEndpoint = '/dashboard/accuracy';
}
