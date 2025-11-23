import 'dart:math';
import 'package:flutter/material.dart';

class ModelVisualizer extends StatelessWidget {
  const ModelVisualizer({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = min(constraints.maxHeight, 220.0);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Random Forest Model',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text('Network-style decision path preview'),
                const SizedBox(height: 12),
                SizedBox(
                  width: width,
                  height: height,
                  child: CustomPaint(
                    painter: _ResponsiveNetworkTreePainter(width: width, height: height),
                    child: Container(),
                  ),
                ),
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _LegendDot(color: Colors.greenAccent, label: 'Low importance'),
                    SizedBox(height: 6),
                    _LegendDot(color: Colors.orangeAccent, label: 'Medium importance'),
                    SizedBox(height: 6),
                    _LegendDot(color: Colors.redAccent, label: 'High importance'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: const [
                    Icon(Icons.info_outline, size: 16),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Node size represents importance; connections indicate decision flow.',
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        SizedBox(
          width: 120,
          child: Text(label, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _ResponsiveNetworkTreePainter extends CustomPainter {
  final double width;
  final double height;
  final Random rnd = Random();

  _ResponsiveNetworkTreePainter({required this.width, required this.height});

  @override
  void paint(Canvas canvas, Size size) {
    final nodes = <Offset>[];
    final nodePaint = Paint()..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = Colors.blueAccent.withOpacity(0.5)
      ..strokeWidth = max(1.0, width / 250);

    // Generate random nodes dynamically based on width/height
    final nodeCount = max(8, (width / 50).round());
    for (var i = 0; i < nodeCount; i++) {
      nodes.add(Offset(
        rnd.nextDouble() * width * 0.9 + width * 0.05,
        rnd.nextDouble() * height * 0.7 + height * 0.1,
      ));
    }

    // Connect nodes with random edges
    for (var i = 0; i < nodes.length; i++) {
      for (var j = i + 1; j < nodes.length; j++) {
        if (rnd.nextDouble() < 0.25) {
          canvas.drawLine(nodes[i], nodes[j], linePaint);
        }
      }
    }

    // Draw nodes with size/color based on depth/importance
    for (var i = 0; i < nodes.length; i++) {
      final depth = i % 3;
      nodePaint.color = Color.lerp(Colors.greenAccent, Colors.redAccent, depth / 2)!;
      final radius = 6 + rnd.nextDouble() * (width / 100); // scale with width
      canvas.drawCircle(nodes[i], radius, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
