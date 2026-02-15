import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../models/paginated_response.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final ApiClient _apiClient;

  DashboardRepositoryImpl(this._apiClient);

  @override
  Future<DashboardStats> getStats() async {
    try {
      final response =
          await _apiClient.client.get(ApiConstants.dashboardStatsEndpoint);
      return DashboardStats.fromJson(response.data);
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to fetch stats: ${e.message}');
      }
      throw Exception('Failed to fetch stats: $e');
    }
  }

  @override
  Future<PaginatedProductResponse> getHistory(
      {int page = 1, int limit = 20}) async {
    try {
      final response = await _apiClient.client.get(
        ApiConstants.historyEndpoint,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      return PaginatedProductResponse.fromJson(response.data);
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to fetch history: ${e.message}');
      }
      throw Exception('Failed to fetch history: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getRecent() async {
    try {
      final response = await _apiClient.client.get(ApiConstants.recentEndpoint);
      if (response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to fetch recent: ${e.message}');
      }
      throw Exception('Failed to fetch recent: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getMaterials() async {
    try {
      final response =
          await _apiClient.client.get(ApiConstants.materialsEndpoint);
      if (response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to fetch materials: ${e.message}');
      }
      throw Exception('Failed to fetch materials: $e');
    }
  }

  @override
  Future<Map<String, int>> getAlerts() async {
    try {
      final response = await _apiClient.client.get(ApiConstants.alertsEndpoint);
      if (response.data is Map) {
        return Map<String, int>.from(response.data
            .map((key, value) => MapEntry(key, value is int ? value : 0)));
      }
      return {'unknown': 0, 'lowConfidence': 0, 'repeatedScan': 0};
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to fetch alerts: ${e.message}');
      }
      throw Exception('Failed to fetch alerts: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getAccuracy() async {
    try {
      final response =
          await _apiClient.client.get(ApiConstants.accuracyEndpoint);
      if (response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to fetch accuracy data: ${e.message}');
      }
      throw Exception('Failed to fetch accuracy data: $e');
    }
  }
}
