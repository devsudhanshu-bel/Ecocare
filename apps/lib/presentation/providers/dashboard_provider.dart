import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/providers/repository_providers.dart';
import '../blocs/dashboard/dashboard_state.dart';
import '../../../data/models/paginated_response.dart';
import '../../../data/models/product_model.dart';

part 'dashboard_provider.g.dart';

@Riverpod(keepAlive: true)
class Dashboard extends _$Dashboard {
  @override
  FutureOr<DashboardState> build() async {
    return _fetchData('today');
  }

  String _currentRange = 'today';
  String _currentSearch = '';

  Future<DashboardState> _fetchData(String range) async {
    _currentRange = range;
    final repository = ref.read(dashboardRepositoryProvider);

    try {
      final results = await Future.wait([
        repository.getStats(range: range, search: _currentSearch),
        repository.getHistory(search: _currentSearch),
        repository.getRecent(range: range, search: _currentSearch),
        repository.getMaterials(range: range, search: _currentSearch),
        repository.getAlerts(range: range, search: _currentSearch),
        repository.getAccuracy(search: _currentSearch),
      ]);

      return DashboardLoaded(
        stats: results[0] as dynamic,
        history: (results[1] as PaginatedResponse<Product>).data,
        recentItems: results[2] as List<Map<String, dynamic>>,
        materials: results[3] as List<Map<String, dynamic>>,
        alerts: results[4] as Map<String, int>,
        accuracyTrend: results[5] as List<Map<String, dynamic>>,
        selectedRange: _currentRange,
        searchQuery: _currentSearch,
      );
    } catch (e) {
      return DashboardError('Failed to load dashboard: ${e.toString()}');
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => await _fetchData(_currentRange));
  }

  Future<void> setRange(String range) async {
    _currentRange = range;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => await _fetchData(_currentRange));
  }

  Future<void> setSearch(String search) async {
    if (_currentSearch == search) return;
    _currentSearch = search;

    // Automatically switch to 'lifetime' scope when searching to ensure results are found
    // irrespective of when they were created.
    if (_currentSearch.isNotEmpty) {
      _currentRange = 'lifetime';
    } else {
      // Optional: Reset to 'today' when clearing search?
      // For now, let's keep the current range or default to today if it was lifetime?
      // Keeping current range is safer UX usually, but if we forced lifetime, we might want to revert?
      // Let's just leave it as is, user can click "Today" if they want.
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => await _fetchData(_currentRange));
  }
}
