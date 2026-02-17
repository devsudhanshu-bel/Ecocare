import '../../data/models/product_model.dart';
import '../../data/models/paginated_response.dart';

import '../entities/dashboard_stats.dart';

abstract class DashboardRepository {
  Future<DashboardStats> getStats({String range = 'today'});
  Future<PaginatedResponse<Product>> getHistory({
    int page = 1,
    int limit = 20,
    String? type,
    String? search,
    int? minConfidence,
  });
  Future<List<Map<String, dynamic>>> getRecent({String range = 'today'});
  Future<List<Map<String, dynamic>>> getMaterials({String range = 'today'});
  Future<Map<String, int>> getAlerts({String range = 'today'});
  Future<List<Map<String, dynamic>>> getAccuracy();
}
