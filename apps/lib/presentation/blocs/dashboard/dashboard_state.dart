import '../../../data/models/product_model.dart';
import '../../../domain/entities/dashboard_stats.dart';

abstract class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardStats stats;
  final List<Product> history;
  final List<Map<String, dynamic>> recentItems;
  final List<Map<String, dynamic>> materials;
  final Map<String, int> alerts;
  final List<Map<String, dynamic>> accuracyTrend;
  final String selectedRange;
  final String searchQuery;

  DashboardLoaded({
    required this.stats,
    required this.history,
    this.recentItems = const [],
    this.materials = const [],
    this.alerts = const {},
    this.accuracyTrend = const [],
    this.selectedRange = 'today',
    this.searchQuery = '',
  });
}

class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
}
