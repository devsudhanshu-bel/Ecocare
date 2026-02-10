import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final int totalItems;
  final String detectionRate;
  final int errorItems;

  const DashboardStats({
    required this.totalItems,
    required this.detectionRate,
    required this.errorItems,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalItems: json['totalItems'] ?? 0,
      detectionRate: json['detectionRate'] ?? '0%',
      errorItems: json['errorItems'] ?? 0,
    );
  }

  DashboardStats copyWith({
    int? totalItems,
    String? detectionRate,
    int? errorItems,
  }) {
    return DashboardStats(
      totalItems: totalItems ?? this.totalItems,
      detectionRate: detectionRate ?? this.detectionRate,
      errorItems: errorItems ?? this.errorItems,
    );
  }

  @override
  List<Object> get props => [totalItems, detectionRate, errorItems];
}
