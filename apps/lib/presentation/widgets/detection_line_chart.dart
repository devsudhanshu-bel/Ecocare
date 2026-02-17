import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

class DetectionLineChart extends StatelessWidget {
  final List<Map<String, dynamic>> trendData;

  const DetectionLineChart({super.key, required this.trendData});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    // Build spots from backend accuracy trend data
    final spots = <FlSpot>[];
    for (int i = 0; i < trendData.length; i++) {
      final count = (trendData[i]['count'] ?? 0).toDouble();
      spots.add(FlSpot(i.toDouble(), count));
    }

    // Compute chart bounds
    final maxX = spots.isEmpty ? 10.0 : (spots.length - 1).toDouble();
    final maxY = spots.isEmpty
        ? 100.0
        : (spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.2)
            .ceilToDouble()
            .clamp(10.0, double.infinity);
    final yInterval =
        maxY > 0 ? (maxY / 5).ceilToDouble().clamp(1.0, double.infinity) : 1.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.detectionAccuracyTrend, // Localized
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          if (spots.isEmpty)
            SizedBox(
              height: 230,
              child: Center(
                child: Text(
                  l10n.noTrendData, // Localized
                  style: TextStyle(color: theme.colorScheme.secondary),
                ),
              ),
            )
          else
            SizedBox(
              height: 230,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: maxX,
                  minY: 0,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: yInterval,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: theme.dividerColor.withValues(alpha: 0.2),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: yInterval,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              fontSize: 10,
                              color: theme.colorScheme.secondary,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval:
                            (maxX / 7).ceilToDouble().clamp(1, double.infinity),
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= trendData.length) {
                            return const SizedBox.shrink();
                          }
                          final dateStr = trendData[idx]['date'] ?? '';
                          // Show short date (e.g., "01/15")
                          final parts = dateStr.toString().split('-');
                          final label = parts.length >= 3
                              ? '${parts[1]}/${parts[2]}'
                              : dateStr.toString();
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 9,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: theme.colorScheme.primary,
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, barData) {
                          return spot.x == spots.last.x;
                        },
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 6,
                            color: theme.colorScheme.primary,
                            strokeWidth: 4,
                            strokeColor: theme.colorScheme.surface,
                          );
                        },
                      ),
                      spots: spots,
                      belowBarData: BarAreaData(
                        show: true,
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
