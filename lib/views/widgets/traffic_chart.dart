import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../controllers/dashboard_controller.dart';

class TrafficChart extends StatelessWidget {
  const TrafficChart({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DashboardController>();
    final attack = max(1, ctrl.attackCount);
    final normal = max(1, ctrl.normalCount);

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Traffic Classification',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 36,
                        sections: [
                          PieChartSectionData(
                            value: attack.toDouble(),
                            title: '$attack',
                            color: Colors.redAccent,
                            radius: 60,
                            titleStyle: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          PieChartSectionData(
                            value: normal.toDouble(),
                            title: '$normal',
                            color: Colors.tealAccent.shade200,
                            radius: 60,
                            titleStyle: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _legendDot(Colors.redAccent, 'Attack'),
                      const SizedBox(width: 12),
                      _legendDot(Colors.tealAccent.shade200, 'Normal'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total: ${ctrl.totalPackets}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text('Attack: ${ctrl.attackCount}'),
                  const SizedBox(height: 6),
                  Text('Normal: ${ctrl.normalCount}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color c, String label) => Row(
    children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label),
    ],
  );
}
