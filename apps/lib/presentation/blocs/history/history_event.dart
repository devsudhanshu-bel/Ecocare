import 'package:equatable/equatable.dart';

abstract class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

class HistoryStarted extends HistoryEvent {
  final String? type;
  final String? search;
  final int? minConfidence;

  const HistoryStarted({this.type, this.search, this.minConfidence});

  @override
  List<Object?> get props => [type, search, minConfidence];
}

class HistoryFilterChanged extends HistoryEvent {
  final String? type;
  final String? search;
  final int? minConfidence;

  const HistoryFilterChanged({this.type, this.search, this.minConfidence});

  @override
  List<Object?> get props => [type, search, minConfidence];
}

class HistoryRefreshed extends HistoryEvent {}

class HistoryLoadMore extends HistoryEvent {}
