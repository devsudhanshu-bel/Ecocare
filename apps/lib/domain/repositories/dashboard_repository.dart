import '../../data/models/paginated_response.dart';

import '../entities/dashboard_stats.dart';

abstract class DashboardRepository {
  Future<DashboardStats> getStats();
  Future<PaginatedProductResponse> getHistory({int page = 1, int limit = 20});
  Future<List<Map<String, dynamic>>> getRecent();
  Future<List<Map<String, dynamic>>> getMaterials();
  Future<Map<String, int>> getAlerts();
  Future<List<Map<String, dynamic>>> getAccuracy();
}
