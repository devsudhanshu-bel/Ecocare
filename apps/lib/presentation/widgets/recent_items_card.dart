import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';
import 'dashboard_glass_card.dart';

class RecentItemsCard extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const RecentItemsCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return DashboardGlassCard(
      opacity: theme.brightness == Brightness.dark ? 0.08 : 0.04,
      borderRadius: 24,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n.recentItemsDetected,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: Text(l10n.source,
                  style: const TextStyle(fontSize: 12, color: Colors.grey))),
          Text(l10n.timestamps,
              style: const TextStyle(fontSize: 12, color: Colors.grey))
        ]),
        const Divider(),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(l10n.noRecentDetections,
                  style: const TextStyle(color: Colors.grey)),
            ),
          )
        else
          ...items.map((item) {
            final source = item['source'] ?? 'Unknown';
            final dateStr = item['date'] ?? '';
            String formattedDate;
            try {
              final date = DateTime.parse(dateStr.toString());
              formattedDate = DateFormat('dd/MM/yyyy').format(date);
            } catch (_) {
              formattedDate = dateStr.toString();
            }
            return _row(source, formattedDate);
          }),
      ]),
    );
  }

  Widget _row(String source, String date) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [Expanded(child: Text(source)), Text(date)]));
  }
}
