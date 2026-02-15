import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RecentItemsCard extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const RecentItemsCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Recent Items Detected',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        const Row(children: [
          Expanded(
              child: Text('Source',
                  style: TextStyle(fontSize: 12, color: Colors.grey))),
          Text('Time Stamps',
              style: TextStyle(fontSize: 12, color: Colors.grey))
        ]),
        const Divider(),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text('No recent detections',
                  style: TextStyle(color: Colors.grey)),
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
