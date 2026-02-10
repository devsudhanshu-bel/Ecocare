import '../../data/models/product_model.dart';

import '../entities/dashboard_stats.dart';

abstract class DashboardRepository {
  Future<DashboardStats> getStats();
  Future<List<Product>> getHistory();
  Future<List<Map<String, dynamic>>> getRecent();
  Future<List<Map<String, dynamic>>> getMaterials();
  Future<Map<String, int>> getAlerts();
  Future<List<Map<String, dynamic>>> getAccuracy();
}
