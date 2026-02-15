import 'product_model.dart';

class PaginatedProductResponse {
  final List<Product> data;
  final PaginationMetadata pagination;

  PaginatedProductResponse({
    required this.data,
    required this.pagination,
  });

  factory PaginatedProductResponse.fromJson(Map<String, dynamic> json) {
    return PaginatedProductResponse(
      data:
          (json['data'] as List).map((item) => Product.fromJson(item)).toList(),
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
