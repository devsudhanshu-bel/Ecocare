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
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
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
          final errorMessage = _getErrorMessage(e);

          if (e.response?.statusCode == 401) {
            // Unauthenticated - clear token
            final secureStorage = getIt<SecureStorageService>();
            await secureStorage.delete('token');
          }

          // Wrap error in a more descriptive message for the repository layer
          return handler.next(
            e.copyWith(message: errorMessage),
          );
        },
      ),
    );

    // Optional: Add logging interceptor in debug mode
    // if (kDebugMode) {
    //   _dio.interceptors.add(LogInterceptor(responseBody: true, requestBody: true));
    // }
  }

  String _getErrorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your internet.';
      case DioExceptionType.badResponse:
        final data = e.response?.data;
        if (data is Map && data.containsKey('message')) {
          return data['message'];
        }
        return 'Server error: ${e.response?.statusCode}';
      case DioExceptionType.cancel:
        return 'Request cancelled';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please try again.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  Dio get client => _dio;
}
