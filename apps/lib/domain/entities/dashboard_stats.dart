import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final int totalItems;
  final String detectionRate;
  final int errorItems;
  final String comparison;
  final MaterialYield materialYield;

  const DashboardStats({
    required this.totalItems,
    required this.detectionRate,
    required this.errorItems,
    required this.comparison,
    required this.materialYield,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalItems: json['totalItems'] ?? 0,
      detectionRate: json['detectionRate'] ?? '0%',
      errorItems: json['errorItems'] ?? 0,
      comparison: json['comparison'] ?? '0',
      materialYield: MaterialYield.fromJson(
          json['materialYield'] is Map<String, dynamic>
              ? json['materialYield']
              : {}),
    );
  }

  DashboardStats copyWith({
    int? totalItems,
    String? detectionRate,
    int? errorItems,
    String? comparison,
    MaterialYield? materialYield,
  }) {
    return DashboardStats(
      totalItems: totalItems ?? this.totalItems,
      detectionRate: detectionRate ?? this.detectionRate,
      errorItems: errorItems ?? this.errorItems,
      comparison: comparison ?? this.comparison,
      materialYield: materialYield ?? this.materialYield,
    );
  }

  @override
  List<Object> get props =>
      [totalItems, detectionRate, errorItems, comparison, materialYield];
}

class MaterialYield extends Equatable {
  final int metals;
  final int semiconductors;
  final int battery;
  final int structure;

  const MaterialYield({
    required this.metals,
    required this.semiconductors,
    required this.battery,
    required this.structure,
  });

  factory MaterialYield.fromJson(dynamic json) {
    if (json is! Map) {
      return const MaterialYield(
          metals: 0, semiconductors: 0, battery: 0, structure: 0);
    }
    return MaterialYield(
      metals: json['metals'] ?? 0,
      semiconductors: json['semiconductors'] ?? 0,
      battery: json['battery'] ?? 0,
      structure: json['structure'] ?? 0,
    );
  }

  @override
  List<Object> get props => [metals, semiconductors, battery, structure];
}
