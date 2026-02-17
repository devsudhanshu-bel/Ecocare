import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../models/paginated_response.dart';
import '../models/product_model.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final ApiClient _apiClient;

  DashboardRepositoryImpl(this._apiClient);

  @override
  Future<DashboardStats> getStats({String range = 'today'}) async {
    try {
      final response = await _apiClient.client.get(
        ApiConstants.dashboardStatsEndpoint,
        queryParameters: {'range': range.toLowerCase()},
      );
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
  Future<PaginatedResponse<Product>> getHistory({
    int page = 1,
    int limit = 20,
    String? type,
    String? search,
    int? minConfidence,
  }) async {
    try {
      final response = await _apiClient.client.get(
        ApiConstants.historyEndpoint,
        queryParameters: {
          'page': page,
          'limit': limit,
          if (type != null && type != 'All') 'type': type,
          if (search != null && search.isNotEmpty) 'search': search,
          if (minConfidence != null) 'minConfidence': minConfidence,
        },
      );

      return PaginatedResponse<Product>.fromJson(
          response.data, Product.fromJson);
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data['message'] ??
            'Failed to fetch history: ${e.message}');
      }
      throw Exception('Failed to fetch history: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getRecent({String range = 'today'}) async {
    try {
      final response = await _apiClient.client.get(
        ApiConstants.recentEndpoint,
        queryParameters: {'range': range.toLowerCase()},
      );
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
  Future<List<Map<String, dynamic>>> getMaterials(
      {String range = 'today'}) async {
    try {
      final response = await _apiClient.client.get(
        ApiConstants.materialsEndpoint,
        queryParameters: {'range': range.toLowerCase()},
      );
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
  Future<Map<String, int>> getAlerts({String range = 'today'}) async {
    try {
      final response = await _apiClient.client.get(
        ApiConstants.alertsEndpoint,
        queryParameters: {'range': range.toLowerCase()},
      );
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
