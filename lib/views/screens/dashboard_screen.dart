import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/dashboard_controller.dart';
import '../widgets/real_time_card.dart';
import '../widgets/traffic_chart.dart';
import '../widgets/file_upload_card.dart';
import '../widgets/model_visualizer.dart';
import '../widgets/live_monitoring_card.dart';
import '../widgets/history_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI-Based Intrusion Detection System'),
        actions: [
          Row(
            children: [
              Icon(controller.attackDetected ? Icons.warning_amber : Icons.check_circle_outline),
              const SizedBox(width: 6),
              Text(controller.attackDetected ? 'Attack Detected' : 'Normal'),
              const SizedBox(width: 12),
            ],
          ),
        ],
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        final isWide = constraints.maxWidth > 900;
        return Padding(
          padding: const EdgeInsets.all(12.0),
          child: isWide ? _wideLayout() : _narrowLayout(),
        );
      }),
    );
  }

  Widget _wideLayout() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: const [
              RealTimeCard(),
              SizedBox(height: 10),
              TrafficChart(),
              SizedBox(height: 10),
              LiveMonitoringCard(),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: const [
              FileUploadCard(),
              SizedBox(height: 10),
              ModelVisualizer(),
              SizedBox(height: 10),
              HistoryCard(),
            ],
          ),
        )
      ],
    );
  }

  Widget _narrowLayout() {
    return SingleChildScrollView(
      child: Column(
        children: const [
          RealTimeCard(),
          SizedBox(height: 10),
          TrafficChart(),
          SizedBox(height: 10),
          FileUploadCard(),
          SizedBox(height: 10),
          ModelVisualizer(),
          SizedBox(height: 10),
          LiveMonitoringCard(),
          SizedBox(height: 10),
          HistoryCard(),
        ],
      ),
    );
  }
}
