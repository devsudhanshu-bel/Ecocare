class PaginatedResponse<T> {
  final List<T> data;
  final PaginationMetadata pagination;

  PaginatedResponse({
    required this.data,
    required this.pagination,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return PaginatedResponse<T>(
      data: (json['data'] as List).map((item) => fromJsonT(item)).toList(),
      pagination: PaginationMetadata.fromJson(json['pagination']),
    );
  }
}

class PaginationMetadata {
  final int totalCount;
  final int currentPage;
  final int totalPages;

  PaginationMetadata({
    required this.totalCount,
    required this.currentPage,
    required this.totalPages,
  });

  factory PaginationMetadata.fromJson(Map<String, dynamic> json) {
    return PaginationMetadata(
      totalCount: json['totalCount'] ?? 0,
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
