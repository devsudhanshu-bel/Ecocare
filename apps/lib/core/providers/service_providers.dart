import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/secure_storage_service.dart';
import '../network/api_client.dart';
import '../di/service_locator.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  return getIt<SharedPreferences>();
});

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});
