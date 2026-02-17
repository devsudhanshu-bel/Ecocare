// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'EcoCare';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get history => 'History';

  @override
  String get settings => 'Settings';

  @override
  String get profile => 'Profile';

  @override
  String get notifications => 'Notifications';

  @override
  String get logout => 'Logout';

  @override
  String get share => 'Share';

  @override
  String get search => 'Search';

  @override
  String get retry => 'Retry';

  @override
  String get todayDetectionRate => 'Today\'s Detection Rate';

  @override
  String get totalItemsAnalysed => 'Total Items Analysed';

  @override
  String get errorUnknownItems => 'Error / Unknown Items';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get lifetime => 'Lifetime';

  @override
  String get general => 'General';

  @override
  String monthOverMonth(String value) {
    return '$value% month over month';
  }

  @override
  String get welcomeTitle1 => 'Precision Detection';

  @override
  String get welcomeDesc1 =>
      'Advanced AI-powered identification of modern circuitry and rare earth materials.';

  @override
  String get welcomeTitle2 => 'Smart Recovery';

  @override
  String get welcomeDesc2 =>
      'Optimize your resource extraction with real-time analytics and material yield reports.';

  @override
  String get welcomeTitle3 => 'Sustainable Future';

  @override
  String get welcomeDesc3 =>
      'Track your ecological footprint and contribute to a circular economy in electronics.';

  @override
  String get alertsAndNotifications => 'Alerts & Notifications';

  @override
  String get noAlerts => 'No alerts';

  @override
  String unknownItemsDetected(int count) {
    return 'Unknown Items Detected: $count';
  }

  @override
  String lowConfidenceDetections(int count) {
    return 'Low Confidence Detections: $count';
  }

  @override
  String repeatedScansRequired(int count) {
    return 'Repeated Scans Required: $count';
  }

  @override
  String get recentItemsDetected => 'Recent Items Detected';

  @override
  String get source => 'Source';

  @override
  String get timestamps => 'Time Stamps';

  @override
  String get noRecentDetections => 'No recent detections';

  @override
  String get accuracyTrend => 'Accuracy Trend';

  @override
  String get materialsDetected => 'Materials Detected';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get noNotificationsYet => 'No notifications yet';

  @override
  String get noNotificationsDesc =>
      'We will notify you when something important happens.';

  @override
  String get detectionHistory => 'Detection History';

  @override
  String get searchHint => 'Search brand or model...';

  @override
  String get all => 'All';

  @override
  String get smartphone => 'Smartphone';

  @override
  String get laptop => 'Laptop';

  @override
  String get tablet => 'Tablet';

  @override
  String get anyConfidence => 'Any Confidence';

  @override
  String get noHistoryFound => 'No history items found';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get historyTourDesc =>
      'Access all your previous device detections and material recovery reports here.';

  @override
  String get notificationsTourDesc =>
      'Stay updated with real-time alerts about new detections and system status.';

  @override
  String get statsTourDesc =>
      'Monitor your daily detection rates and total recovered materials at a glance.';

  @override
  String get accountProfile => 'Account Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get changePassword => 'Change Password';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signinToContinue => 'Sign in to continue to your account';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get signin => 'Sign in';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get google => 'Google';

  @override
  String get dontHaveAccount => 'Don\'t have an account? ';

  @override
  String get createAccount => 'Create Account';

  @override
  String get joinEcoCare => 'Join EcoCare to start tracking your impact';

  @override
  String get fullName => 'Full Name';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get hindi => 'Hindi';

  @override
  String get notAuthenticated => 'Not authenticated';

  @override
  String get min6Chars => 'Min. 6 characters';

  @override
  String get login => 'Login';

  @override
  String get signup => 'Sign up';

  @override
  String get weekly => 'Weekly';

  @override
  String get settingsSymbol => 'Settings';

  @override
  String get skip => 'Skip';

  @override
  String get getStarted => 'Get Started';

  @override
  String get next => 'Next';

  @override
  String get noInternet => 'No Internet Connection';

  @override
  String get offline => 'Offline';

  @override
  String get detectionAccuracyTrend => 'Detection Accuracy Trend';

  @override
  String get noTrendData => 'No trend data yet';

  @override
  String get topDetectedCategories => 'Top Detected Categories';

  @override
  String get noDetectionData => 'No detection data yet';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get noChangesToSave => 'No changes to save';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get enterName => 'Enter your name';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get pickImage => 'Pick Image';

  @override
  String get consistentWithLastPeriod => 'Consistent with last period';

  @override
  String get vsLastPeriod => 'vs last period';

  @override
  String get volumeChange => 'volume change';

  @override
  String get stableVolume => 'Stable volume';

  @override
  String get requiresAttention => 'Requires attention';
}
