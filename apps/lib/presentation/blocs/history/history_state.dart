import 'package:equatable/equatable.dart';
import '../../../data/models/product_model.dart';

abstract class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object> get props => [];
}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {
  final List<Product> history;
  final bool hasReachedMax;
  final int totalCount;
  final List<String> categories;

  const HistoryLoaded({
    required this.history,
    this.hasReachedMax = false,
    this.totalCount = 0,
    this.categories = const [],
  });

  @override
  List<Object> get props => [history, hasReachedMax, totalCount, categories];

  HistoryLoaded copyWith({
    List<Product>? history,
    bool? hasReachedMax,
    int? totalCount,
    List<String>? categories,
  }) {
    return HistoryLoaded(
      history: history ?? this.history,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      totalCount: totalCount ?? this.totalCount,
      categories: categories ?? this.categories,
    );
  }
}

class HistoryError extends HistoryState {
  final String message;

  const HistoryError(this.message);

  @override
  List<Object> get props => [message];
}
