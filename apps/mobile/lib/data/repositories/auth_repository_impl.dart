import 'dart:convert';
import 'package:dio/dio.dart';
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

  Future<void> _saveUser(UserModel user) async {
    await _prefs.setString('user', jsonEncode(user.toJson()));
  }
}
