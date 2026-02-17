import 'package:flutter/foundation.dart';

class ApiConstants {
  // Use --dart-define=BACKEND_IP=192.168.1.x to override
  static const String _envIp = String.fromEnvironment('BACKEND_IP');

  static String _manualHost = '';

  /// Sets the host manually (e.g., after automated detection in main)
  static void setHost(String host) {
    _manualHost = host;
  }

  static String get host {
    if (_manualHost.isNotEmpty) return _manualHost;
    if (_envIp.isNotEmpty) {
      return _envIp.startsWith('http') ? _envIp : 'http://$_envIp:5000';
    }

    // Default emulator/simulator hosts
    if (kIsWeb) return 'http://localhost:5000';
    // Platform.isAndroid logic is handled dynamically in main.dart via DeviceInfoPlugin
    // This avoids forcing 10.0.2.2 on physical devices
    return 'http://localhost:5000';
  }

  static String get baseUrl => '$host/api';
  static String get socketUrl => host;

  // Authentication
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/signup';
  static const String userEndpoint = '/user/profile';

  // Password Reset
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  static const String verifyOtpEndpoint = '/auth/verify-otp';
  static const String resetPasswordEndpoint = '/auth/reset-password';

  // Dashboard & Detections
  static const String dashboardStatsEndpoint = '/dashboard/stats';
  static const String historyEndpoint = '/dashboard/history';
  static const String dashboardAddEndpoint = '/dashboard/add';
  static const String recentEndpoint = '/dashboard/recent';
  static const String materialsEndpoint = '/dashboard/materials';
  static const String alertsEndpoint = '/dashboard/alerts';
  static const String accuracyEndpoint = '/dashboard/accuracy';

  // Notifications
  static const String notificationsEndpoint = '/notifications';
  static String notificationReadEndpoint(String id) =>
      '/notifications/$id/read';
  static const String notificationReadAllEndpoint = '/notifications/read-all';
  static const String reportCSVEndpoint = '/reports/csv';
}
