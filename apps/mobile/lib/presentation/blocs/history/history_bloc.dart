import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/dashboard_repository.dart';
import 'history_event.dart';
import 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final DashboardRepository _repository;

  HistoryBloc(this._repository) : super(HistoryInitial()) {
    on<HistoryStarted>(_onStarted);
    on<HistoryRefreshed>(_onRefreshed);
  }

  Future<void> _onStarted(
      HistoryStarted event, Emitter<HistoryState> emit) async {
    emit(HistoryLoading());
    try {
      final history = await _repository.getHistory();
      emit(HistoryLoaded(history));
    } catch (e) {
      emit(const HistoryError('Failed to fetch history'));
    }
  }

  Future<void> _onRefreshed(
      HistoryRefreshed event, Emitter<HistoryState> emit) async {
    try {
      final history = await _repository.getHistory();
      emit(HistoryLoaded(history));
    } catch (e) {
      emit(const HistoryError('Failed to refresh history'));
    }
  }
}
