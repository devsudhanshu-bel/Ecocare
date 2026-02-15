import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/dashboard_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository repository;

  DashboardBloc(this.repository) : super(DashboardInitial()) {
    on<DashboardStarted>(_onDashboardStarted);
  }

  Future<void> _onDashboardStarted(
    DashboardStarted event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());

    try {
      // Fetch all dashboard data in parallel
      final results = await Future.wait([
        repository.getStats(),
        repository.getHistory(),
        repository.getRecent(),
        repository.getMaterials(),
        repository.getAlerts(),
        repository.getAccuracy(),
      ]);

      emit(DashboardLoaded(
        stats: results[0] as dynamic,
        history: results[1] as dynamic,
        recentItems: results[2] as List<Map<String, dynamic>>,
        materials: results[3] as List<Map<String, dynamic>>,
        alerts: results[4] as Map<String, int>,
        accuracyTrend: results[5] as List<Map<String, dynamic>>,
      ));
    } catch (e) {
      emit(DashboardError('Failed to load dashboard: ${e.toString()}'));
    }
  }
}
