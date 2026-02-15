import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../services/secure_storage_service.dart';
import '../di/service_locator.dart';

class ApiClient {
  final Dio _dio;

  ApiClient()
      : _dio = Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: {
              'Content-Type': 'application/json',
            },
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final secureStorage = getIt<SecureStorageService>();
          final token = await secureStorage.read('token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            // Unauthenticated - clear token and notify app
            final secureStorage = getIt<SecureStorageService>();
            await secureStorage.delete('token');
            // User profile can stay for now, but token removal will trigger Unauthenticated state on next AppStarted or check
          }
          return handler.next(e);
        },
      ),
    );
  }

  Dio get client => _dio;
}
