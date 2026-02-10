class Product {
  final int id;
  final String brand;
  final String modelOrSeries;
  final String deviceCategory;
  final String image;
  final Map<String, String> visibleSpecs;
  final List<String> metals;
  final List<String> semiconductors;
  final List<String> batteryMaterials;
  final List<String> structuralMaterials;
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
    return Product(
      id: json['id'] is int ? json['id'] : (json['_id']?.hashCode ?? 0),
      brand: json['brand'] ?? 'Unknown',
      modelOrSeries: json['model'] ?? json['model_or_series'] ?? 'Unknown',
      deviceCategory: json['category'] ?? json['product_type'] ?? 'Unknown',
      image: json['image'] ?? '',
      visibleSpecs: Map<String, String>.from(json['specs'] ?? {}),
      metals: List<String>.from(json['metals'] ?? []),
      semiconductors: List<String>.from(json['semiconductors'] ?? []),
      batteryMaterials: List<String>.from(json['battery'] ?? json['battery_materials'] ?? []),
      structuralMaterials: List<String>.from(json['structure'] ?? json['structural_materials'] ?? []),
      confidence: rawConfidence > 1 ? rawConfidence / 100.0 : rawConfidence,
    );
  }
}
