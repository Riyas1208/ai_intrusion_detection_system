import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/dashboard_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/packet.dart';

class RealTimeCard extends StatelessWidget {
  const RealTimeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DashboardController>();

    // Use livePackets instead of recentPackets
    final recent = ctrl.livePackets.take(12).toList();
    final totalPackets = recent.length;
    final attackCount = recent.where((p) => p.status == PacketStatus.attack).length;
    final normalCount = totalPackets - attackCount;

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        attackCount > 0 ? Icons.dangerous : Icons.check_circle,
                        size: 36,
                        color: attackCount > 0 ? Colors.redAccent : Colors.greenAccent,
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            attackCount > 0 ? 'Attack Detected' : 'All Clear',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            attackCount > 0 ? 'Immediate action recommended' : 'Systems nominal',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      _statChip('Total', totalPackets.toString()),
                      _statChip('Attack', attackCount.toString()),
                      _statChip('Normal', normalCount.toString()),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: SizedBox(
                height: 80,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Live Ingress'),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 40,
                      child: _MiniSparkline(
                        values: recent
                            .map((p) => (p.meta['score'] as num?)?.toDouble() ?? 0.0)
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(String label, String val) {
    return Chip(
      label: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 11)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _MiniSparkline extends StatelessWidget {
  final List<double> values;
  const _MiniSparkline({required this.values, super.key});

  @override
  Widget build(BuildContext context) {
    final spots = List.generate(values.length, (i) => FlSpot(i.toDouble(), values[i]));

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blue.withOpacity(0.2),
            ),
            color: Colors.blue,
            dotData: FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}
