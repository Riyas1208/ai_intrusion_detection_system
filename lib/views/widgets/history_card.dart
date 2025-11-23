import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/dashboard_controller.dart';
import '../../models/analysis.dart';

class HistoryCard extends StatelessWidget {
  const HistoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DashboardController>();
    final list = ctrl.history;

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Analysis History',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No uploads analyzed yet.'),
              )
            else
              SizedBox(
                height: 280, // fixed height to allow scrolling
                child: ListView.separated(
                  itemCount: list.length > 8 ? 8 : list.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, index) => _historyTile(list[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _historyTile(AnalysisEntry e) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: const CircleAvatar(
        child: Icon(Icons.insert_drive_file),
      ),
      title: Text(
        e.fileName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(e.date.toLocal().toString().split('.')[0]),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('Attacks: ${e.attackCount}', style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('Normal: ${e.normalCount}'),
        ],
      ),
    );
  }
}
