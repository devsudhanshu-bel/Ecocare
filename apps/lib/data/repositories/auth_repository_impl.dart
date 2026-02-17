import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/services/secure_storage_service.dart';
import '../../data/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;
  final SecureStorageService _secureStorage;

  AuthRepositoryImpl(this._apiClient, this._prefs, this._secureStorage);

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await _apiClient.client.post(
        ApiConstants.loginEndpoint,
        data: {'email': email, 'password': password},
      );

      final token = response.data['token'];
      final user = UserModel.fromJson(response.data['user']);

      await _secureStorage.write('token', token);
      await _saveUser(user);

      return user;
    } catch (e) {
      if (e is DioException) {
        throw Exception(
            e.response?.data['message'] ?? 'Login failed: ${e.message}');
      }
      throw Exception('Login failed: $e');
    }
  }

  @override
  Future<UserModel> register(String name, String email, String password) async {
    try {
      final response = await _apiClient.client.post(
        ApiConstants.registerEndpoint,
        data: {'name': name, 'email': email, 'password': password},
      );

      final token = response.data['token'];
      final user = UserModel.fromJson(response.data['user']);

      await _secureStorage.write('token', token);
      await _saveUser(user);

      return user;
    } catch (e) {
      if (e is DioException) {
        throw Exception(
            e.response?.data['message'] ?? 'Registration failed: ${e.message}');
      }
      throw Exception('Registration failed: $e');
    }
  }

  @override
  Future<void> logout() async {
    await _secureStorage.delete('token');
    await _prefs.remove('user');
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final token = await _secureStorage.read('token');
    if (token == null) return null;

    // First try to get cached user
    final userJson = _prefs.getString('user');
    if (userJson != null) {
      try {
        final userData = jsonDecode(userJson);
        return UserModel.fromJson(userData);
      } catch (_) {
        // If cached data is corrupt, try fetching from backend
      }
    }

    // Fetch from backend if we have a token
    try {
      final response = await _apiClient.client.get(ApiConstants.userEndpoint);
      final user = UserModel.fromJson(response.data);
      await _saveUser(user);
      return user;
    } catch (e) {
      // Token may be expired, clear it
      await _secureStorage.delete('token');
      await _prefs.remove('user');
      return null;
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    try {
      await _apiClient.client.post(
        ApiConstants.forgotPasswordEndpoint,
        data: {'email': email},
      );
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ?? 'Failed to send OTP');
      }
      throw Exception('Failed to send OTP: $e');
    }
  }

  @override
  Future<void> verifyOtp(String email, String otp) async {
    try {
      await _apiClient.client.post(
        ApiConstants.verifyOtpEndpoint,
        data: {'email': email, 'otp': otp},
      );
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ?? 'Invalid OTP');
      }
      throw Exception('Invalid OTP: $e');
    }
  }

  @override
  Future<void> resetPassword(
      String email, String otp, String newPassword) async {
    try {
      await _apiClient.client.post(
        ApiConstants.resetPasswordEndpoint,
        data: {
          'email': email,
          'otp': otp,
          'password': newPassword,
        },
      );
    } catch (e) {
      if (e is DioException) {
        throw Exception(
            e.response?.data['message'] ?? 'Failed to reset password');
      }
      throw Exception('Failed to reset password: $e');
    }
  }

  @override
  Future<UserModel> updateProfile(
      {String? name, String? email, XFile? image}) async {
    try {
      dynamic data;
      if (image != null) {
        data = FormData.fromMap({
          if (name != null) 'name': name,
          if (email != null) 'email': email,
          'image':
              await MultipartFile.fromFile(image.path, filename: image.name),
        });
      } else {
        data = {
          if (name != null) 'name': name,
          if (email != null) 'email': email,
        };
      }

      final response = await _apiClient.client.put(
        ApiConstants.userEndpoint,
        data: data,
      );

      final user = UserModel.fromJson(response.data);
      await _saveUser(user);
      return user;
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Profile update failed: ${e.message}');
      }
      throw Exception('Profile update failed: $e');
    }
  }

  Future<void> _saveUser(UserModel user) async {
    await _prefs.setString('user', jsonEncode(user.toJson()));
  }
}
