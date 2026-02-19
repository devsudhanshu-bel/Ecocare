import 'package:flutter/material.dart';
import '../../../data/models/product_model.dart';

class HistoryCard extends StatelessWidget {
  final Product product;

  const HistoryCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE
            Center(
              child: product.image.isNotEmpty &&
                      product.image.startsWith('http')
                  ? Image.network(
                      product.image,
                      height: 130,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 130,
                          color: Colors.grey[200],
                          child:
                              const Icon(Icons.image_not_supported, size: 40),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return SizedBox(
                          height: 130,
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                    )
                  : Container(
                      height: 130,
                      color: Colors.grey[200],
                      child: const Icon(Icons.devices,
                          size: 40, color: Colors.grey),
                    ),
            ),

            const SizedBox(height: 12),

            // TITLE
            Text(
              '${product.brand} ${product.modelOrSeries}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              product.deviceCategory,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 12),

            // SPECIFICATIONS
            const Text(
              'Specifications',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 6),

            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: product.visibleSpecs.entries
                  .map(
                    (e) => _chip('${e.key}: ${e.value}'),
                  )
                  .toList(),
            ),

            const SizedBox(height: 12),

            // MINERALS DETECTED (MAIN HEADING)
            const SizedBox(height: 12),
            const Text(
              'Minerals Detected',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 6),

            _section('Metals', product.metals),
            _section('Semiconductors', product.semiconductors),
            _section('Battery Materials', product.batteryMaterials),
            _section('Structural Materials', product.structuralMaterials),

            const SizedBox(height: 12),

            // CONFIDENCE
            const Text(
              'Confidence',
              style: TextStyle(fontSize: 12),
            ),

            const SizedBox(height: 6),

            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: product.confidence,
                    minHeight: 4,
                    backgroundColor: Colors.grey.shade300,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(product.confidence * 100).toInt()}%',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // SECTION BUILDER
  Widget _section(String title, Map<String, String> items) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: items.entries
                .map((e) => _chip('${e.key}: ${e.value}'))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11),
      ),
    );
  }
}
