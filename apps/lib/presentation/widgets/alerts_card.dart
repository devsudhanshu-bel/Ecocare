import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'dashboard_glass_card.dart';

class AlertsCard extends StatelessWidget {
  final Map<String, int> alerts;

  const AlertsCard({super.key, required this.alerts});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final unknown = alerts['unknown'] ?? 0;
    final lowConfidence = alerts['lowConfidence'] ?? 0;
    final repeatedScan = alerts['repeatedScan'] ?? 0;
    final total = unknown + lowConfidence + repeatedScan;

    return DashboardGlassCard(
      opacity: theme.brightness == Brightness.dark ? 0.08 : 0.04,
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.alertsAndNotifications,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (total == 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('No alerts', style: TextStyle(color: Colors.grey)),
              ),
            )
          else ...[
            if (unknown > 0)
              _AlertItem(
                  Icons.close, Colors.red, 'Unknown Items Detected: $unknown'),
            if (lowConfidence > 0)
              _AlertItem(Icons.info, Colors.orange,
                  'Low Confidence Detections: $lowConfidence'),
            if (repeatedScan > 0)
              _AlertItem(Icons.circle, Colors.blue,
                  'Repeated Scans Required: $repeatedScan'),
          ],
        ],
      ),
    );
  }
}

class _AlertItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _AlertItem(this.icon, this.color, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
