import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object> get props => [];
}

class DashboardStarted extends DashboardEvent {}

class DashboardStatsUpdated extends DashboardEvent {
  // Can add payload here if socket sends full stats
  // For now, it might trigger a re-fetch or contain the increment
  final dynamic data;

  const DashboardStatsUpdated(this.data);

  @override
  List<Object> get props => [data];
}
