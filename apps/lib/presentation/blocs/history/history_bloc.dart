import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/dashboard_repository.dart';
import 'history_event.dart';
import 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final DashboardRepository _repository;
  int _currentPage = 1;
  static const int _limit = 20;

  String? _type;
  String? _search;
  int? _minConfidence;

  HistoryBloc(this._repository) : super(HistoryInitial()) {
    on<HistoryStarted>(_onStarted);
    on<HistoryFilterChanged>(_onFilterChanged);
    on<HistoryRefreshed>(_onRefreshed);
    on<HistoryLoadMore>(_onLoadMore);
  }

  Future<void> _onStarted(
      HistoryStarted event, Emitter<HistoryState> emit) async {
    _type = event.type;
    _search = event.search;
    _minConfidence = event.minConfidence;
    await _fetchInitial(emit);
  }

  Future<void> _onFilterChanged(
      HistoryFilterChanged event, Emitter<HistoryState> emit) async {
    _type = event.type;
    _search = event.search;
    _minConfidence = event.minConfidence;
    await _fetchInitial(emit);
  }

  Future<void> _onRefreshed(
      HistoryRefreshed event, Emitter<HistoryState> emit) async {
    await _fetchInitial(emit);
  }

  Future<void> _fetchInitial(Emitter<HistoryState> emit) async {
    emit(HistoryLoading());
    _currentPage = 1;
    try {
      final response = await _repository.getHistory(
        page: _currentPage,
        limit: _limit,
        type: _type,
        search: _search,
        minConfidence: _minConfidence,
      );
      emit(HistoryLoaded(
        history: response.data,
        hasReachedMax:
            response.pagination.currentPage >= response.pagination.totalPages,
        totalCount: response.pagination.totalCount,
      ));
    } catch (e) {
      emit(const HistoryError('Failed to fetch history'));
    }
  }

  Future<void> _onLoadMore(
      HistoryLoadMore event, Emitter<HistoryState> emit) async {
    if (state is! HistoryLoaded) return;
    final currentState = state as HistoryLoaded;
    if (currentState.hasReachedMax) return;

    try {
      final nextPage = _currentPage + 1;
      final response = await _repository.getHistory(
        page: nextPage,
        limit: _limit,
        type: _type,
        search: _search,
        minConfidence: _minConfidence,
      );

      _currentPage = nextPage;
      emit(HistoryLoaded(
        history: List.from(currentState.history)..addAll(response.data),
        hasReachedMax:
            response.pagination.currentPage >= response.pagination.totalPages,
        totalCount: response.pagination.totalCount,
      ));
    } catch (e) {
      // For load more, we might want a different error state or just log it
    }
  }
}
