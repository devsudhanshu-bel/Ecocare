import 'package:flutter/material.dart';
import '../../../data/models/product_model.dart';

class HistoryCard extends StatelessWidget {
  final Product product;

  const HistoryCard({super.key, required this.product});

  @override
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 1,
      color: theme.cardTheme.color ?? theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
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
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest
                                .withOpacity(0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.image_not_supported,
                              size: 40,
                              color: theme.colorScheme.onSurfaceVariant),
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
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.devices,
                          size: 40, color: theme.colorScheme.onSurfaceVariant),
                    ),
            ),

            const SizedBox(height: 12),

            // TITLE
            Text(
              '${product.brand} ${product.modelOrSeries}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              product.deviceCategory,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 12),

            // SPECIFICATIONS
            Text(
              'Specifications',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: product.visibleSpecs.entries
                  .map(
                    (e) => _chip(context, '${e.key}: ${e.value}'),
                  )
                  .toList(),
            ),

            const SizedBox(height: 12),

            // MINERALS DETECTED (MAIN HEADING)
            const SizedBox(height: 12),
            Text(
              'Minerals Detected',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            _section(context, 'Metals', product.metals),
            _section(context, 'Semiconductors', product.semiconductors),
            _section(context, 'Battery Materials', product.batteryMaterials),
            _section(
                context, 'Structural Materials', product.structuralMaterials),

            const SizedBox(height: 12),

            // CONFIDENCE
            Text(
              'Confidence',
              style: theme.textTheme.bodySmall,
            ),

            const SizedBox(height: 6),

            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: product.confidence,
                    minHeight: 4,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest
                        .withOpacity(0.5),
                    color: _getConfidenceColor(product.confidence),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(product.confidence * 100).toInt()}%',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _getConfidenceColor(product.confidence),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.9) return Colors.green;
    if (confidence >= 0.7) return Colors.orange;
    return Colors.red;
  }

  // SECTION BUILDER
  Widget _section(
      BuildContext context, String title, Map<String, String> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: items.entries
                .map((e) => _chip(context, '${e.key}: ${e.value}'))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.dividerColor.withOpacity(0.1),
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 11,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
