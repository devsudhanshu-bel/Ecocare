import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/providers/repository_providers.dart';
import '../blocs/dashboard/dashboard_state.dart';

part 'dashboard_provider.g.dart';

@riverpod
class Dashboard extends _$Dashboard {
  @override
  FutureOr<DashboardState> build() async {
    return _fetchData('today');
  }

  String _currentRange = 'today';

  Future<DashboardState> _fetchData(String range) async {
    _currentRange = range;
    final repository = ref.read(dashboardRepositoryProvider);

    try {
      final results = await Future.wait([
        repository.getStats(range: range),
        repository.getHistory(),
        repository.getRecent(range: range),
        repository.getMaterials(range: range),
        repository.getAlerts(range: range),
        repository.getAccuracy(),
      ]);

      return DashboardLoaded(
        stats: results[0] as dynamic,
        history: results[1] as dynamic,
        recentItems: results[2] as List<Map<String, dynamic>>,
        materials: results[3] as List<Map<String, dynamic>>,
        alerts: results[4] as Map<String, int>,
        accuracyTrend: results[5] as List<Map<String, dynamic>>,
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
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => await _fetchData(range));
  }
}
