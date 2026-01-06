import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Pie chart data model
class PieChartData {
  final String label;
  final double value;
  final Color color;

  const PieChartData({
    required this.label,
    required this.value,
    required this.color,
  });
}

/// Pie chart widget with legend
class PieChartWidget extends StatelessWidget {
  final List<PieChartData> data;
  final double size;
  final bool showLegend;
  final bool showPercentages;

  const PieChartWidget({
    super.key,
    required this.data,
    this.size = 120,
    this.showLegend = true,
    this.showPercentages = true,
  });

  @override
  Widget build(BuildContext context) {
    final total = data.fold<double>(0, (sum, item) => sum + item.value);

    return Column(
      children: [
        // Pie Chart
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _PieChartPainter(
              data: data,
              total: total,
            ),
          ),
        ),
        
        // Legend
        if (showLegend) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: data.map((item) {
              final percentage = total > 0 ? (item.value / total * 100) : 0;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    showPercentages
                        ? '${item.label} ${percentage.toStringAsFixed(0)}%'
                        : item.label,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final List<PieChartData> data;
  final double total;

  _PieChartPainter({
    required this.data,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    
    double startAngle = -math.pi / 2; // Start from top

    for (final item in data) {
      final sweepAngle = total > 0 ? (item.value / total) * 2 * math.pi : 0.0;
      
      final paint = Paint()
        ..color = item.color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle.toDouble(),
        true,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(_PieChartPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.total != total;
  }
}
