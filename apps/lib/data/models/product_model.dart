import '../../core/constants/api_constants.dart';

class Product {
  final int id;
  final String brand;
  final String modelOrSeries;
  final String deviceCategory;
  final String image;
  final Map<String, String> visibleSpecs;
  final Map<String, String> metals;
  final Map<String, String> semiconductors;
  final Map<String, String> batteryMaterials;
  final Map<String, String> structuralMaterials;
  final double confidence;

  Product({
    required this.id,
    required this.brand,
    required this.modelOrSeries,
    required this.deviceCategory,
    required this.image,
    required this.visibleSpecs,
    required this.metals,
    required this.semiconductors,
    required this.batteryMaterials,
    required this.structuralMaterials,
    required this.confidence,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Backend sends confidence as 0-100, normalize to 0.0-1.0 for UI
    final rawConfidence = (json['confidence'] ?? 0).toDouble();

    // Helper to safely extract Map
    Map<String, String> safeMap(dynamic val) {
      if (val is Map) {
        return Map<String, String>.from(val);
      }
      return {};
    }

    String imagePath = json['image'] ?? '';
    if (imagePath.isNotEmpty && !imagePath.startsWith('http')) {
      // Ensure we don't have double slashes if backend sends /uploads/...
      if (imagePath.startsWith('/')) {
        imagePath = '${ApiConstants.host}$imagePath';
      } else {
        imagePath = '${ApiConstants.host}/$imagePath';
      }
    }

    return Product(
      id: json['id'] is int ? json['id'] : (json['_id']?.hashCode ?? 0),
      brand: json['brand'] ?? 'Unknown',
      modelOrSeries: json['model'] ?? json['model_or_series'] ?? 'Unknown',
      deviceCategory: json['category'] ?? json['product_type'] ?? 'Unknown',
      image: imagePath,
      visibleSpecs: safeMap(json['specs']),
      metals: safeMap(json['metals']),
      semiconductors: safeMap(json['semiconductors']),
      batteryMaterials: safeMap(json['battery'] ?? json['battery_materials']),
      structuralMaterials:
          safeMap(json['structure'] ?? json['structural_materials']),
      confidence: rawConfidence > 1 ? rawConfidence / 100.0 : rawConfidence,
    );
  }
}
