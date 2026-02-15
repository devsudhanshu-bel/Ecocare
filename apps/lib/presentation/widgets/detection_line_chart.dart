import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DetectionLineChart extends StatelessWidget {
  final List<Map<String, dynamic>> trendData;

  const DetectionLineChart({super.key, required this.trendData});

  @override
  Widget build(BuildContext context) {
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detection Accuracy Trend',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (spots.isEmpty)
            const SizedBox(
              height: 230,
              child: Center(
                child: Text('No trend data yet',
                    style: TextStyle(color: Colors.grey)),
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
                          color: Theme.of(context).dividerColor,
                          strokeWidth: 1);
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
                            style: const TextStyle(fontSize: 10),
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
                          return Text(
                            label,
                            style: const TextStyle(fontSize: 9),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: Colors.black,
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, barData) {
                          return spot.x == spots.last.x;
                        },
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 6,
                            color: Colors.black,
                            strokeWidth: 6,
                            strokeColor: Colors.grey.shade300,
                          );
                        },
                      ),
                      spots: spots,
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
