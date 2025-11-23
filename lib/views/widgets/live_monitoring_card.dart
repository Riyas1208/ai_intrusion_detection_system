import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/dashboard_controller.dart';
import '../../models/packet.dart';

class LiveMonitoringCard extends StatelessWidget {
  const LiveMonitoringCard({super.key});

  String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    final s = t.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DashboardController>();
    final packets = ctrl.livePackets.take(40).toList(); // show last 40 packets

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        height: 300,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Live Network Monitoring',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ListView.separated(
                  itemCount: packets.length,
                  separatorBuilder: (_, __) => const Divider(height: 6),
                  itemBuilder: (context, idx) {
                    final p = packets[idx];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      leading: CircleAvatar(
                        radius: 18,
                        backgroundColor: p.status == PacketStatus.attack ? Colors.redAccent : Colors.green,
                        child: Icon(
                          p.status == PacketStatus.attack ? Icons.warning : Icons.check,
                          color: Colors.black87,
                          size: 18,
                        ),
                      ),
                      title: Text('${p.srcIp} → ${p.dstIp}', style: const TextStyle(fontSize: 13)),
                      subtitle: Text(
                        '${_formatTime(p.timestamp)} • ${p.meta['proto']} • ${p.meta['size']} bytes',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        p.status == PacketStatus.attack ? 'Attack' : 'Normal',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: p.status == PacketStatus.attack ? Colors.redAccent : Colors.green,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
